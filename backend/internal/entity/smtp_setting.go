package entity

import "time"

type SmtpSetting struct {
	ID          uint      `gorm:"primaryKey" json:"id"`
	Host        string    `gorm:"type:varchar(255)" json:"host"`
	Port        int       `json:"port"`
	Username    string    `gorm:"type:varchar(255)" json:"username"`
	Password    string    `gorm:"type:varchar(255)" json:"password"`
	SenderName  string    `gorm:"type:varchar(255)" json:"sender_name"`
	SenderEmail string    `gorm:"type:varchar(255)" json:"sender_email"`
	UpdatedAt   time.Time `json:"updated_at"`
}
