package dto

import "time"

type BudgetRequest struct {
	CategoryID uint    `json:"category_id" binding:"required"`
	Nominal    float64 `json:"nominal" binding:"required,gt=0"`
	Bulan      int     `json:"bulan" binding:"required,min=1,max=12"`
	Tahun      int     `json:"tahun" binding:"required,min=2000"`
}

type BudgetResponse struct {
	ID        uint             `json:"id"`
	UserID    uint             `json:"user_id"`
	Category  CategoryResponse `json:"category"`
	Nominal   float64          `json:"nominal"`
	Bulan     int              `json:"bulan"`
	Tahun     int              `json:"tahun"`
	CreatedAt time.Time        `json:"created_at"`
	UpdatedAt time.Time        `json:"updated_at"`
}

type BudgetProgressResponse struct {
	CategoryID uint             `json:"category_id"`
	Category   CategoryResponse `json:"category"`
	Limit      float64          `json:"limit"`
	Spent      float64          `json:"spent"`
	Remaining  float64          `json:"remaining"`
	Progress   float64          `json:"progress"` // percentage (0.0 to 100.0+)
}
