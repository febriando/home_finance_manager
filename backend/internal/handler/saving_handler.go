package handler

import (
	"net/http"
	"strconv"

	"backend/internal/dto"
	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type SavingHandler struct {
	savingService service.SavingService
}

func NewSavingHandler(savingService service.SavingService) *SavingHandler {
	return &SavingHandler{savingService: savingService}
}

func (h *SavingHandler) Create(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	var req dto.SavingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.savingService.Create(userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusCreated, "Saving goal created successfully", res)
}

func (h *SavingHandler) FindByID(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	res, err := h.savingService.FindByID(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusNotFound, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Saving goal retrieved successfully", res)
}

func (h *SavingHandler) FindAll(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	res, err := h.savingService.FindByUserID(userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Saving goals retrieved successfully", res)
}

func (h *SavingHandler) Update(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	var req dto.SavingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Validation Error", []string{err.Error()})
		return
	}

	res, err := h.savingService.Update(uint(id), userID, req)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Saving goal updated successfully", res)
}

func (h *SavingHandler) Delete(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		helper.ErrorResponse(c, http.StatusBadRequest, "Invalid ID format", nil)
		return
	}

	err = h.savingService.Delete(uint(id), userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Saving goal deleted successfully", nil)
}
