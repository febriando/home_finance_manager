package handler

import (
	"fmt"
	"net/http"
	"path/filepath"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type AuthHandler struct {
	authService service.AuthService
}

func NewAuthHandler(authService service.AuthService) *AuthHandler {
	return &AuthHandler{authService: authService}
}

func (h *AuthHandler) Register(c *gin.Context) {
	var req dto.RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.authService.Register(req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "User registered successfully", res)
}

func (h *AuthHandler) Login(c *gin.Context) {
	var req dto.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.authService.Login(req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusUnauthorized, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Login successful", res)
}

func (h *AuthHandler) RefreshToken(c *gin.Context) {
	var req dto.RefreshRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	newAccessToken, err := h.authService.RefreshToken(req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusUnauthorized, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Token refreshed successfully", gin.H{"access_token": newAccessToken})
}

func (h *AuthHandler) GetProfile(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	profile, err := h.authService.GetProfile(userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, "User not found", nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Profile retrieved successfully", profile)
}

func (h *AuthHandler) UpdateProfile(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.UpdateProfileRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	err := h.authService.UpdateProfile(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to update profile", nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Profile updated successfully", nil)
}

func (h *AuthHandler) ChangePassword(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.ChangePasswordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	err := h.authService.ChangePassword(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Password changed successfully", nil)
}

func (h *AuthHandler) UploadAvatar(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	file, err := c.FormFile("avatar")
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Missing avatar file in form data", nil)
		return
	}

	// Create safe filename
	filename := fmt.Sprintf("%d_%d%s", userID, file.Size, filepath.Ext(file.Filename))
	filePath := filepath.Join("storage", "uploads", filename)

	// Save the file
	if err := c.SaveUploadedFile(file, filePath); err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to save file", []string{err.Error()})
		return
	}

	// Update DB record
	webPath := "/uploads/" + filename
	if err := h.authService.UpdateAvatar(userID, webPath); err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to update database record", nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Avatar uploaded successfully", gin.H{"url": webPath})
}

func (h *AuthHandler) GoogleLogin(c *gin.Context) {
	var req dto.GoogleLoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.authService.GoogleLogin(req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusUnauthorized, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Login Google berhasil", res)
}

func (h *AuthHandler) VerifyEmail(c *gin.Context) {
	token := c.Query("token")
	if token == "" {
		c.Data(http.StatusBadRequest, "text/html; charset=utf-8", []byte(`
			<div style="font-family: sans-serif; text-align: center; margin-top: 50px;">
				<h1 style="color: #e53e3e;">Verifikasi Gagal</h1>
				<p>Token verifikasi tidak ditemukan.</p>
			</div>
		`))
		return
	}

	err := h.authService.VerifyEmail(token)
	if err != nil {
		c.Data(http.StatusBadRequest, "text/html; charset=utf-8", []byte(fmt.Sprintf(`
			<div style="font-family: sans-serif; text-align: center; margin-top: 50px;">
				<h1 style="color: #e53e3e;">Verifikasi Gagal</h1>
				<p>%s</p>
			</div>
		`, err.Error())))
		return
	}

	c.Data(http.StatusOK, "text/html; charset=utf-8", []byte(`
		<!DOCTYPE html>
		<html>
		<head>
			<meta charset="utf-8">
			<title>Verifikasi Berhasil - FamilyKas</title>
			<style>
				body { font-family: 'Segoe UI', sans-serif; background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
				.card { background: white; padding: 40px; border-radius: 8px; border: 1px solid #e2e8f0; box-shadow: 0 4px 6px rgba(0,0,0,0.05); text-align: center; max-width: 400px; }
				h1 { color: #0f2c59; margin-top: 0; }
				p { color: #4a5568; line-height: 1.6; }
			</style>
		</head>
		<body>
			<div class="card">
				<h1>Email Terverifikasi!</h1>
				<p>Selamat, alamat email Anda telah berhasil diverifikasi. Sekarang Anda dapat menggunakan fitur sinkronisasi cloud dengan aman di aplikasi FamilyKas.</p>
				<p style="font-size: 14px; color: #a0aec0; margin-top: 10px;">Anda dapat menutup halaman ini sekarang.</p>
			</div>
		</body>
		</html>
	`))
}

func (h *AuthHandler) ResendVerification(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	err := h.authService.ResendVerification(userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Email verifikasi baru berhasil dikirim", nil)
}
