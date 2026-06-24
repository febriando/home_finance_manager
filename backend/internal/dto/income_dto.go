package dto

import "time"

type IncomeRequest struct {
	CategoryID uint    `json:"category_id" binding:"required"`
	Nominal    float64 `json:"nominal" binding:"required,gt=0"`
	Tanggal    string  `json:"tanggal" binding:"required" example:"2026-06-25"` // YYYY-MM-DD
	Catatan    string  `json:"catatan"`
}

type IncomeResponse struct {
	ID        uint             `json:"id"`
	UserID    uint             `json:"user_id"`
	Category  CategoryResponse `json:"category"`
	Nominal   float64          `json:"nominal"`
	Tanggal   time.Time        `json:"tanggal"`
	Catatan   string           `json:"catatan"`
	CreatedAt time.Time        `json:"created_at"`
	UpdatedAt time.Time        `json:"updated_at"`
}
