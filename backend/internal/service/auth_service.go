package service

import (
	"errors"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/helper"
	"backend/internal/repository"
	"backend/pkg/jwt"
)

type AuthService interface {
	Register(req dto.RegisterRequest) (*dto.AuthResponse, error)
	Login(req dto.LoginRequest) (*dto.AuthResponse, error)
	RefreshToken(req dto.RefreshRequest) (string, error)
	GetProfile(userID uint) (*dto.User, error)
	UpdateProfile(userID uint, req dto.UpdateProfileRequest) error
	ChangePassword(userID uint, req dto.ChangePasswordRequest) error
	UpdateAvatar(userID uint, filePath string) error
}

type authService struct {
	userRepo repository.UserRepository
}

func NewAuthService(userRepo repository.UserRepository) AuthService {
	return &authService{userRepo: userRepo}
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

	user := &entity.User{
		Name:         req.Name,
		Email:        req.Email,
		PasswordHash: hashedPassword,
		Role:         "user",
	}

	err = s.userRepo.Create(user)
	if err != nil {
		return nil, err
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
		},
	}, nil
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
