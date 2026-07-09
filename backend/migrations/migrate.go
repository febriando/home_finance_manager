package migrations

import (
	"log"

	"backend/internal/entity"

	"gorm.io/gorm"
)

func AutoMigrate(db *gorm.DB) {
	log.Println("Running database migrations...")
	err := db.AutoMigrate(
		&entity.User{},
		&entity.Category{},
		&entity.Income{},
		&entity.Expense{},
		&entity.Budget{},
		&entity.Saving{},
		&entity.Notification{},
		&entity.SmtpSetting{},
	)
	if err != nil {
		log.Fatalf("Migration failed: %v", err)
	}
	log.Println("Database migrations completed successfully.")
}
