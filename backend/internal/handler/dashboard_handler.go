package handler

import (
	"net/http"
	"strconv"
	"time"

	"backend/internal/helper"
	"backend/internal/service"

	"github.com/gin-gonic/gin"
)

type DashboardHandler struct {
	dashboardService service.DashboardService
}

func NewDashboardHandler(dashboardService service.DashboardService) *DashboardHandler {
	return &DashboardHandler{dashboardService: dashboardService}
}

func (h *DashboardHandler) GetDashboard(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	res, err := h.dashboardService.GetDashboardData(userID)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Dashboard data retrieved successfully", res)
}

func (h *DashboardHandler) GetReport(c *gin.Context) {
	userID := c.MustGet("userID").(uint)

	reportType := c.Query("type") // "daily", "weekly", "monthly", "yearly"
	if reportType == "" {
		reportType = "monthly"
	}

	yearStr := c.Query("year")
	year := time.Now().Year()
	if yearStr != "" {
		if val, err := strconv.Atoi(yearStr); err == nil {
			year = val
		}
	}

	res, err := h.dashboardService.GetReport(userID, reportType, year)
	if err != nil {
		helper.ErrorResponse(c, http.StatusInternalServerError, err.Error(), nil)
		return
	}

	helper.JSONResponse(c, http.StatusOK, "Report data retrieved successfully", res)
}

func (h *DashboardHandler) ExportPDF(c *gin.Context) {
	// Simple mock PDF export (return a plain text simulating PDF file metadata or mock PDF download)
	c.Header("Content-Disposition", "attachment; filename=financial_report.pdf")
	c.Header("Content-Type", "application/pdf")
	c.String(http.StatusOK, "%PDF-1.4 Mock PDF Data for Home Finance Manager Report")
}

func (h *DashboardHandler) ExportExcel(c *gin.Context) {
	// Simple mock Excel export
	c.Header("Content-Disposition", "attachment; filename=financial_report.xlsx")
	c.Header("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
	c.String(http.StatusOK, "Mock Excel Data for Home Finance Manager Report")
}
