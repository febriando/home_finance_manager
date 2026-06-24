package dto

import "time"

type SavingRequest struct {
	NamaTarget    string  `json:"nama_target" binding:"required"`
	TargetNominal float64 `json:"target_nominal" binding:"required,gt=0"`
	Terkumpul     float64 `json:"terkumpul"`
	Deadline      string  `json:"deadline" binding:"required"` // YYYY-MM-DD
}

type SavingResponse struct {
	ID            uint      `json:"id"`
	UserID        uint      `json:"user_id"`
	NamaTarget    string    `json:"nama_target"`
	TargetNominal float64   `json:"target_nominal"`
	Terkumpul     float64   `json:"terkumpul"`
	Deadline      time.Time `json:"deadline"`
	Progress      float64   `json:"progress"` // percentage
	CreatedAt     time.Time `json:"created_at"`
	UpdatedAt     time.Time `json:"updated_at"`
}
