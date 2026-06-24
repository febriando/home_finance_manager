package handler

import (
	"net/http"
	"strconv"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type IncomeHandler struct {
	incomeService service.IncomeService
}

func NewIncomeHandler(incomeService service.IncomeService) *IncomeHandler {
	return &IncomeHandler{incomeService: incomeService}
}

func (h *IncomeHandler) Create(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.IncomeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.incomeService.Create(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "Income recorded successfully", res)
}

func (h *IncomeHandler) FindByID(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	res, err := h.incomeService.FindByID(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Income retrieved successfully", res)
}

func (h *IncomeHandler) FindAll(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	search := c.Query("search")
	categoryIDStr := c.Query("category_id")
	startDate := c.Query("start_date")
	endDate := c.Query("end_date")
	pageStr := c.Query("page")
	limitStr := c.Query("limit")

	var categoryID uint
	if categoryIDStr != "" {
		if val, err := strconv.ParseUint(categoryIDStr, 10, 32); err == nil {
			categoryID = uint(val)
		}
	}

	page, _ := strconv.Atoi(pageStr)
	limit, _ := strconv.Atoi(limitStr)

	res, total, err := h.incomeService.FindAll(userID, search, categoryID, startDate, endDate, page, limit)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Incomes retrieved successfully", gin.H{
		"items": res,
		"total": total,
		"page":  page,
		"limit": limit,
	})
}

func (h *IncomeHandler) Update(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	var req dto.IncomeRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.incomeService.Update(uint(id), userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Income updated successfully", res)
}

func (h *IncomeHandler) Delete(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	err = h.incomeService.Delete(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Income deleted successfully", nil)
}
