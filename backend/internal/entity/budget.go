package entity

import "time"

type Budget struct {
	ID         uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID     uint      `gorm:"not null;index" json:"user_id"`
	CategoryID uint      `gorm:"not null;index" json:"category_id"`
	Category   Category  `gorm:"foreignKey:CategoryID" json:"category"`
	Nominal    float64   `gorm:"type:decimal(15,2);not null" json:"nominal"`
	Bulan      int       `gorm:"not null" json:"bulan"` // 1-12
	Tahun      int       `gorm:"not null" json:"tahun"`
	CreatedAt  time.Time `json:"created_at"`
	UpdatedAt  time.Time `json:"updated_at"`
}
