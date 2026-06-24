package repository

import (
	"backend/internal/entity"

	"gorm.io/gorm"
)

type BudgetRepository interface {
	Create(budget *entity.Budget) error
	FindByID(id uint) (*entity.Budget, error)
	FindByUserIDAndMonth(userID uint, month, year int) ([]entity.Budget, error)
	FindByCategoryAndMonth(userID uint, categoryID uint, month, year int) (*entity.Budget, error)
	Update(budget *entity.Budget) error
	Delete(id uint) error
}

type budgetRepository struct {
	db *gorm.DB
}

func NewBudgetRepository(db *gorm.DB) BudgetRepository {
	return &budgetRepository{db: db}
}

func (r *budgetRepository) Create(budget *entity.Budget) error {
	return r.db.Create(budget).Error
}

func (r *budgetRepository) FindByID(id uint) (*entity.Budget, error) {
	var budget entity.Budget
	err := r.db.Preload("Category").First(&budget, id).Error
	if err != nil {
		return nil, err
	}
	return &budget, nil
}

func (r *budgetRepository) FindByUserIDAndMonth(userID uint, month, year int) ([]entity.Budget, error) {
	var budgets []entity.Budget
	err := r.db.Preload("Category").Where("user_id = ? AND bulan = ? AND tahun = ?", userID, month, year).Find(&budgets).Error
	return budgets, err
}

func (r *budgetRepository) FindByCategoryAndMonth(userID uint, categoryID uint, month, year int) (*entity.Budget, error) {
	var budget entity.Budget
	err := r.db.Where("user_id = ? AND category_id = ? AND bulan = ? AND tahun = ?", userID, categoryID, month, year).First(&budget).Error
	if err != nil {
		return nil, err
	}
	return &budget, nil
}

func (r *budgetRepository) Update(budget *entity.Budget) error {
	return r.db.Save(budget).Error
}

func (r *budgetRepository) Delete(id uint) error {
	return r.db.Delete(&entity.Budget{}, id).Error
}
