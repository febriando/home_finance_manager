package entity

import "time"

type Income struct {
	ID         uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID     uint      `gorm:"not null;index" json:"user_id"`
	CategoryID uint      `gorm:"not null;index" json:"category_id"`
	Category   Category  `gorm:"foreignKey:CategoryID" json:"category"`
	Nominal    float64   `gorm:"type:decimal(15,2);not null" json:"nominal"`
	Tanggal    time.Time `gorm:"type:date;not null" json:"tanggal"`
	Catatan    string    `gorm:"type:text" json:"catatan"`
	CreatedAt  time.Time `json:"created_at"`
	UpdatedAt  time.Time `json:"updated_at"`
}
