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
