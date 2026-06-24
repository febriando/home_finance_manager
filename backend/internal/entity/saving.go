package entity

import "time"

type Saving struct {
	ID            uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	UserID        uint      `gorm:"not null;index" json:"user_id"`
	NamaTarget    string    `gorm:"type:varchar(255);not null" json:"nama_target"`
	TargetNominal float64   `gorm:"type:decimal(15,2);not null" json:"target_nominal"`
	Terkumpul     float64   `gorm:"type:decimal(15,2);default:0.00" json:"terkumpul"`
	Deadline      time.Time `gorm:"type:date;not null" json:"deadline"`
	CreatedAt     time.Time `json:"created_at"`
	UpdatedAt     time.Time `json:"updated_at"`
}
