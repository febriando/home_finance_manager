package handler

import (
	"backend/database"
	"backend/internal/entity"
	"backend/internal/helper"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

type AdminHandler struct{}

func NewAdminHandler() *AdminHandler {
	return &AdminHandler{}
}

func (h *AdminHandler) GetSMTPSettings(c *gin.Context) {
	var settings entity.SmtpSetting
	err := database.DB.First(&settings).Error
	if err != nil {
		// Return empty default settings
		settings = entity.SmtpSetting{ID: 1}
	}
	helper.JSONResponse(c, http.StatusOK, "SMTP settings retrieved", settings)
}

func (h *AdminHandler) SaveSMTPSettings(c *gin.Context) {
	var req entity.SmtpSetting
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	req.ID = 1
	req.UpdatedAt = time.Now()

	err := database.DB.Save(&req).Error
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to save SMTP settings", nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "SMTP settings saved successfully", req)
}

func (h *AdminHandler) ListUsers(c *gin.Context) {
	var users []entity.User
	err := database.DB.Order("id desc").Find(&users).Error
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to fetch users", nil)
		return
	}
	helper.JSONResponse(c, http.StatusOK, "Users retrieved", users)
}

func (h *AdminHandler) ChangeUserRole(c *gin.Context) {
	idParam := c.Param("id")
	userID, err := strconv.ParseUint(idParam, 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid user ID", nil)
		return
	}

	var req struct {
		Role string `json:"role" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	var user entity.User
	if err := database.DB.First(&user, userID).Error; err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, "User not found", nil)
		return
	}

	user.Role = req.Role
	if err := database.DB.Save(&user).Error; err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, "Failed to update role", nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "User role updated successfully", user)
}

func (h *AdminHandler) GetStats(c *gin.Context) {
	var userCount int64
	var categoryCount int64
	var transactionCount int64

	database.DB.Model(&entity.User{}).Count(&userCount)
	database.DB.Model(&entity.Category{}).Count(&categoryCount)
	
	var incomeCount int64
	var expenseCount int64
	database.DB.Model(&entity.Income{}).Count(&incomeCount)
	database.DB.Model(&entity.Expense{}).Count(&expenseCount)
	transactionCount = incomeCount + expenseCount

	helper.JSONResponse(c, http.StatusOK, "Stats retrieved", gin.H{
		"users_count":        userCount,
		"categories_count":   categoryCount,
		"transactions_count": transactionCount,
	})
}
