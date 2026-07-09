package service

import (
	"crypto/rand"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/helper"
	"backend/internal/repository"
	"backend/pkg/jwt"
)

type AuthService interface {
	Register(req dto.RegisterRequest) (*dto.AuthResponse, error)
	Login(req dto.LoginRequest) (*dto.AuthResponse, error)
	GoogleLogin(req dto.GoogleLoginRequest) (*dto.AuthResponse, error)
	VerifyEmail(token string) error
	ResendVerification(userID uint) error
	RefreshToken(req dto.RefreshRequest) (string, error)
	GetProfile(userID uint) (*dto.User, error)
	UpdateProfile(userID uint, req dto.UpdateProfileRequest) error
	ChangePassword(userID uint, req dto.ChangePasswordRequest) error
	UpdateAvatar(userID uint, filePath string) error
}

type authService struct {
	userRepo    repository.UserRepository
	mailService MailService
}

func NewAuthService(userRepo repository.UserRepository, mailService MailService) AuthService {
	return &authService{userRepo: userRepo, mailService: mailService}
}

func generateRandomToken() string {
	b := make([]byte, 16)
	_, _ = rand.Read(b)
	return fmt.Sprintf("%x", b)
}

func (s *authService) Register(req dto.RegisterRequest) (*dto.AuthResponse, error) {
	// Check if email already registered
	existingUser, _ := s.userRepo.FindByEmail(req.Email)
	if existingUser != nil {
		return nil, errors.New("email is already registered")
	}

	hashedPassword, err := helper.HashPassword(req.Password)
	if err != nil {
		return nil, err
	}

	token := generateRandomToken()
	user := &entity.User{
		Name:              req.Name,
		Email:             req.Email,
		PasswordHash:      hashedPassword,
		Role:              "user",
		IsVerified:        false,
		VerificationToken: token,
	}

	err = s.userRepo.Create(user)
	if err != nil {
		return nil, err
	}

	// Send verification email in a background goroutine
	go func() {
		_ = s.mailService.SendVerificationEmail(user.Email, user.Name, token)
	}()

	accessToken, refreshToken, err := jwt.GenerateTokens(user.ID, user.Role)
	if err != nil {
		return nil, err
	}

	return &dto.AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		User: dto.User{
			ID:             user.ID,
			Name:           user.Name,
			Email:          user.Email,
			Role:           user.Role,
			ProfilePicture: user.ProfilePicture,
			IsVerified:     user.IsVerified,
		},
	}, nil
}

func (s *authService) Login(req dto.LoginRequest) (*dto.AuthResponse, error) {
	user, err := s.userRepo.FindByEmail(req.Email)
	if err != nil {
		return nil, errors.New("invalid email or password")
	}

	err = helper.CheckPassword(user.PasswordHash, req.Password)
	if err != nil {
		return nil, errors.New("invalid email or password")
	}

	accessToken, refreshToken, err := jwt.GenerateTokens(user.ID, user.Role)
	if err != nil {
		return nil, err
	}

	return &dto.AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		User: dto.User{
			ID:             user.ID,
			Name:           user.Name,
			Email:          user.Email,
			Role:           user.Role,
			ProfilePicture: user.ProfilePicture,
			IsVerified:     user.IsVerified,
		},
	}, nil
}

type GoogleClaims struct {
	Sub           string `json:"sub"`
	Email         string `json:"email"`
	EmailVerified string `json:"email_verified"`
	Name          string `json:"name"`
	Picture       string `json:"picture"`
}

func (s *authService) GoogleLogin(req dto.GoogleLoginRequest) (*dto.AuthResponse, error) {
	// Verify Google ID token
	resp, err := http.Get("https://oauth2.googleapis.com/tokeninfo?id_token=" + req.TokenId)
	if err != nil {
		return nil, errors.New("gagal memvalidasi token Google")
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, errors.New("token Google tidak valid")
	}

	var claims GoogleClaims
	err = json.NewDecoder(resp.Body).Decode(&claims)
	if err != nil {
		return nil, errors.New("gagal membaca data klaim Google")
	}

	if claims.Email == "" {
		return nil, errors.New("email Google tidak ditemukan")
	}

	// 1. Check if user already exists by Google ID
	user, _ := s.userRepo.FindByGoogleID(claims.Sub)
	if user == nil {
		// 2. Check if user already exists by Email
		user, _ = s.userRepo.FindByEmail(claims.Email)
		if user != nil {
			// Link Google ID to existing account
			user.GoogleID = &claims.Sub
			if claims.EmailVerified == "true" {
				user.IsVerified = true
			}
			if user.ProfilePicture == "" {
				user.ProfilePicture = claims.Picture
			}
			_ = s.userRepo.Update(user)
		} else {
			// 3. Create new user with Google details
			randomPass := generateRandomToken()
			hashedPass, _ := helper.HashPassword(randomPass)
			isVerified := claims.EmailVerified == "true"
			
			user = &entity.User{
				Name:           claims.Name,
				Email:          claims.Email,
				PasswordHash:   hashedPass,
				GoogleID:       &claims.Sub,
				ProfilePicture: claims.Picture,
				Role:           "user",
				IsVerified:     isVerified,
			}
			
			err = s.userRepo.Create(user)
			if err != nil {
				return nil, err
			}
		}
	}

	accessToken, refreshToken, err := jwt.GenerateTokens(user.ID, user.Role)
	if err != nil {
		return nil, err
	}

	return &dto.AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
		User: dto.User{
			ID:             user.ID,
			Name:           user.Name,
			Email:          user.Email,
			Role:           user.Role,
			ProfilePicture: user.ProfilePicture,
			IsVerified:     user.IsVerified,
		},
	}, nil
}

func (s *authService) VerifyEmail(token string) error {
	user, err := s.userRepo.FindByVerificationToken(token)
	if err != nil {
		return errors.New("tautan verifikasi tidak valid atau kedaluwarsa")
	}

	user.IsVerified = true
	user.VerificationToken = ""
	return s.userRepo.Update(user)
}

func (s *authService) ResendVerification(userID uint) error {
	user, err := s.userRepo.FindByID(userID)
	if err != nil {
		return errors.New("user tidak ditemukan")
	}

	if user.IsVerified {
		return errors.New("akun Anda sudah terverifikasi")
	}

	token := generateRandomToken()
	user.VerificationToken = token
	err = s.userRepo.Update(user)
	if err != nil {
		return err
	}

	go func() {
		_ = s.mailService.SendVerificationEmail(user.Email, user.Name, token)
	}()

	return nil
}

func (s *authService) RefreshToken(req dto.RefreshRequest) (string, error) {
	claims, err := jwt.ValidateRefreshToken(req.RefreshToken)
	if err != nil {
		return "", errors.New("invalid refresh token")
	}

	user, err := s.userRepo.FindByID(claims.UserID)
	if err != nil {
		return "", errors.New("user not found")
	}

	// Only generate a new access token
	accessToken, _, err := jwt.GenerateTokens(user.ID, user.Role)
	return accessToken, err
}

func (s *authService) GetProfile(userID uint) (*dto.User, error) {
	user, err := s.userRepo.FindByID(userID)
	if err != nil {
		return nil, err
	}

	return &dto.User{
		ID:             user.ID,
		Name:           user.Name,
		Email:          user.Email,
		Role:           user.Role,
		ProfilePicture: user.ProfilePicture,
		IsVerified:     user.IsVerified,
	}, nil
}

func (s *authService) UpdateProfile(userID uint, req dto.UpdateProfileRequest) error {
	user, err := s.userRepo.FindByID(userID)
	if err != nil {
		return err
	}

	user.Name = req.Name
	return s.userRepo.Update(user)
}

func (s *authService) ChangePassword(userID uint, req dto.ChangePasswordRequest) error {
	user, err := s.userRepo.FindByID(userID)
	if err != nil {
		return err
	}

	err = helper.CheckPassword(user.PasswordHash, req.OldPassword)
	if err != nil {
		return errors.New("incorrect old password")
	}

	newHashed, err := helper.HashPassword(req.NewPassword)
	if err != nil {
		return err
	}

	user.PasswordHash = newHashed
	return s.userRepo.Update(user)
}

func (s *authService) UpdateAvatar(userID uint, filePath string) error {
	user, err := s.userRepo.FindByID(userID)
	if err != nil {
		return err
	}

	user.ProfilePicture = filePath
	return s.userRepo.Update(user)
}
