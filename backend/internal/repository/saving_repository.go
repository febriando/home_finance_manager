package repository

import (
	"backend/internal/entity"

	"gorm.io/gorm"
)

type SavingRepository interface {
	Create(saving *entity.Saving) error
	FindByID(id uint) (*entity.Saving, error)
	FindByUserID(userID uint) ([]entity.Saving, error)
	Update(saving *entity.Saving) error
	Delete(id uint) error
}

type savingRepository struct {
	db *gorm.DB
}

func NewSavingRepository(db *gorm.DB) SavingRepository {
	return &savingRepository{db: db}
}

func (r *savingRepository) Create(saving *entity.Saving) error {
	return r.db.Create(saving).Error
}

func (r *savingRepository) FindByID(id uint) (*entity.Saving, error) {
	var saving entity.Saving
	err := r.db.First(&saving, id).Error
	if err != nil {
		return nil, err
	}
	return &saving, nil
}

func (r *savingRepository) FindByUserID(userID uint) ([]entity.Saving, error) {
	var savings []entity.Saving
	err := r.db.Where("user_id = ?", userID).Find(&savings).Error
	return savings, err
}

func (r *savingRepository) Update(saving *entity.Saving) error {
	return r.db.Save(saving).Error
}

func (r *savingRepository) Delete(id uint) error {
	return r.db.Delete(&entity.Saving{}, id).Error
}
