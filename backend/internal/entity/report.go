package entity

import "time"

type WeeklySumItem struct {
	WeekNum int     `gorm:"column:week_num" json:"week_num"`
	Total   float64 `gorm:"column:total" json:"total"`
}

type DailySumItem struct {
	Date  time.Time `gorm:"column:date" json:"date"`
	Total float64   `gorm:"column:total" json:"total"`
}

type MonthlySumItem struct {
	Month int     `gorm:"column:month" json:"month"`
	Total float64 `gorm:"column:total" json:"total"`
}

type YearlySumItem struct {
	Year  int     `gorm:"column:year" json:"year"`
	Total float64 `gorm:"column:total" json:"total"`
}

type CategorySumItem struct {
	CategoryID uint    `gorm:"column:category_id"`
	Name       string  `gorm:"column:name"`
	Total      float64 `gorm:"column:total"`
	Color      string  `gorm:"column:color"`
}
