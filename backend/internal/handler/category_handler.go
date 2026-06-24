package handler

import (
	"net/http"
	"strconv"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type CategoryHandler struct {
	categoryService service.CategoryService
}

func NewCategoryHandler(categoryService service.CategoryService) *CategoryHandler {
	return &CategoryHandler{categoryService: categoryService}
}

func (h *CategoryHandler) Create(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.CategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.categoryService.Create(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "Category created successfully", res)
}

func (h *CategoryHandler) FindByID(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	res, err := h.categoryService.FindByID(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Category retrieved successfully", res)
}

func (h *CategoryHandler) FindAll(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	res, err := h.categoryService.FindByUserID(userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Categories retrieved successfully", res)
}

func (h *CategoryHandler) Update(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	var req dto.CategoryRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.categoryService.Update(uint(id), userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Category updated successfully", res)
}

func (h *CategoryHandler) Delete(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	err = h.categoryService.Delete(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Category deleted successfully", nil)
}
