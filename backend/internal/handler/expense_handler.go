package handler

import (
	"net/http"
	"strconv"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type ExpenseHandler struct {
	expenseService service.ExpenseService
}

func NewExpenseHandler(expenseService service.ExpenseService) *ExpenseHandler {
	return &ExpenseHandler{expenseService: expenseService}
}

func (h *ExpenseHandler) Create(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.ExpenseRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.expenseService.Create(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "Expense recorded successfully", res)
}

func (h *ExpenseHandler) FindByID(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	res, err := h.expenseService.FindByID(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Expense retrieved successfully", res)
}

func (h *ExpenseHandler) FindAll(c *gin.Context) {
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

	res, total, err := h.expenseService.FindAll(userID, search, categoryID, startDate, endDate, page, limit)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Expenses retrieved successfully", gin.H{
		"items": res,
		"total": total,
		"page":  page,
		"limit": limit,
	})
}

func (h *ExpenseHandler) Update(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	var req dto.ExpenseRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.expenseService.Update(uint(id), userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Expense updated successfully", res)
}

func (h *ExpenseHandler) Delete(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	err = h.expenseService.Delete(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Expense deleted successfully", nil)
}
