package handler

import (
	"net/http"
	"strconv"
	"time"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type BudgetHandler struct {
	budgetService service.BudgetService
}

func NewBudgetHandler(budgetService service.BudgetService) *BudgetHandler {
	return &BudgetHandler{budgetService: budgetService}
}

func (h *BudgetHandler) Create(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.BudgetRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.budgetService.Create(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "Budget created successfully", res)
}

func (h *BudgetHandler) FindByID(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	res, err := h.budgetService.FindByID(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Budget retrieved successfully", res)
}

func (h *BudgetHandler) FindAll(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	monthStr := c.Query("month")
	yearStr := c.Query("year")

	now := time.Now()
	month := int(now.Month())
	year := now.Year()

	if monthStr != "" {
		if val, err := strconv.Atoi(monthStr); err == nil {
			month = val
		}
	}
	if yearStr != "" {
		if val, err := strconv.Atoi(yearStr); err == nil {
			year = val
		}
	}

	res, err := h.budgetService.FindByUserIDAndMonth(userID, month, year)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Budgets retrieved successfully", res)
}

func (h *BudgetHandler) Update(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	var req dto.BudgetRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.budgetService.Update(uint(id), userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Budget updated successfully", res)
}

func (h *BudgetHandler) Delete(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	err = h.budgetService.Delete(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Budget deleted successfully", nil)
}

func (h *BudgetHandler) GetProgress(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	monthStr := c.Query("month")
	yearStr := c.Query("year")

	now := time.Now()
	month := int(now.Month())
	year := now.Year()

	if monthStr != "" {
		if val, err := strconv.Atoi(monthStr); err == nil {
			month = val
		}
	}
	if yearStr != "" {
		if val, err := strconv.Atoi(yearStr); err == nil {
			year = val
		}
	}

	res, err := h.budgetService.GetProgress(userID, month, year)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Budgets progress retrieved successfully", res)
}
