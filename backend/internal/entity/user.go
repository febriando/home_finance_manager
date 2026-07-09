package entity

import "time"

type User struct {
	ID                uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	Name              string    `gorm:"type:varchar(255);not null" json:"name"`
	Email             string    `gorm:"type:varchar(191);uniqueIndex;not null" json:"email"`
	PasswordHash      string    `gorm:"type:varchar(255);not null" json:"-"`
	Role              string    `gorm:"type:varchar(50);default:'user'" json:"role"`
	ProfilePicture    string    `gorm:"type:varchar(255)" json:"profile_picture"`
	IsVerified        bool      `gorm:"type:tinyint(1);default:0" json:"is_verified"`
	VerificationToken string    `gorm:"type:varchar(255)" json:"-"`
	GoogleID          *string   `gorm:"type:varchar(255);uniqueIndex" json:"google_id"`
	CreatedAt         time.Time `json:"created_at"`
	UpdatedAt         time.Time `json:"updated_at"`
}
