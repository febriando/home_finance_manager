package repository

import (
	"time"

	"backend/internal/entity"

	"gorm.io/gorm"
)

type ExpenseRepository interface {
	Create(expense *entity.Expense) error
	FindByID(id uint) (*entity.Expense, error)
	FindAll(userID uint, search string, categoryID uint, startDate, endDate string, limit, offset int) ([]entity.Expense, int64, error)
	Update(expense *entity.Expense) error
	Delete(id uint) error
	GetSumByUserID(userID uint) (float64, error)
	GetSumByUserIDAndMonth(userID uint, month, year int) (float64, error)
	GetWeeklySum(userID uint, start, end time.Time) ([]entity.WeeklySumItem, error)
	GetDailySum(userID uint, start, end time.Time) ([]entity.DailySumItem, error)
	GetMonthlySum(userID uint, year int) ([]entity.MonthlySumItem, error)
	GetYearlySum(userID uint) ([]entity.YearlySumItem, error)
	GetExpensesByCategory(userID uint, month, year int) ([]entity.CategorySumItem, error)
}

type expenseRepository struct {
	db *gorm.DB
}

func NewExpenseRepository(db *gorm.DB) ExpenseRepository {
	return &expenseRepository{db: db}
}

func (r *expenseRepository) Create(expense *entity.Expense) error {
	return r.db.Create(expense).Error
}

func (r *expenseRepository) FindByID(id uint) (*entity.Expense, error) {
	var expense entity.Expense
	err := r.db.Preload("Category").First(&expense, id).Error
	if err != nil {
		return nil, err
	}
	return &expense, nil
}

func (r *expenseRepository) FindAll(userID uint, search string, categoryID uint, startDate, endDate string, limit, offset int) ([]entity.Expense, int64, error) {
	var expenses []entity.Expense
	var total int64

	query := r.db.Model(&entity.Expense{}).Where("user_id = ?", userID)

	if search != "" {
		query = query.Where("catatan LIKE ?", "%"+search+"%")
	}
	if categoryID > 0 {
		query = query.Where("category_id = ?", categoryID)
	}
	if startDate != "" {
		query = query.Where("tanggal >= ?", startDate)
	}
	if endDate != "" {
		query = query.Where("tanggal <= ?", endDate)
	}

	err := query.Count(&total).Error
	if err != nil {
		return nil, 0, err
	}

	err = query.Preload("Category").Order("tanggal desc, id desc").Limit(limit).Offset(offset).Find(&expenses).Error
	return expenses, total, err
}

func (r *expenseRepository) Update(expense *entity.Expense) error {
	return r.db.Save(expense).Error
}

func (r *expenseRepository) Delete(id uint) error {
	return r.db.Delete(&entity.Expense{}, id).Error
}

func (r *expenseRepository) GetSumByUserID(userID uint) (float64, error) {
	var sum float64
	err := r.db.Model(&entity.Expense{}).Where("user_id = ?", userID).Select("COALESCE(SUM(nominal), 0)").Scan(&sum).Error
	return sum, err
}

func (r *expenseRepository) GetSumByUserIDAndMonth(userID uint, month, year int) (float64, error) {
	var sum float64
	err := r.db.Model(&entity.Expense{}).Where("user_id = ? AND MONTH(tanggal) = ? AND YEAR(tanggal) = ?", userID, month, year).Select("COALESCE(SUM(nominal), 0)").Scan(&sum).Error
	return sum, err
}

func (r *expenseRepository) GetWeeklySum(userID uint, start, end time.Time) ([]entity.WeeklySumItem, error) {
	var results []entity.WeeklySumItem
	err := r.db.Model(&entity.Expense{}).
		Select("WEEK(tanggal) as week_num, SUM(nominal) as total").
		Where("user_id = ? AND tanggal BETWEEN ? AND ?", userID, start, end).
		Group("week_num").
		Scan(&results).Error
	return results, err
}

func (r *expenseRepository) GetDailySum(userID uint, start, end time.Time) ([]entity.DailySumItem, error) {
	var results []entity.DailySumItem
	err := r.db.Model(&entity.Expense{}).
		Select("tanggal as date, SUM(nominal) as total").
		Where("user_id = ? AND tanggal BETWEEN ? AND ?", userID, start, end).
		Group("tanggal").
		Order("tanggal").
		Scan(&results).Error
	return results, err
}

func (r *expenseRepository) GetMonthlySum(userID uint, year int) ([]entity.MonthlySumItem, error) {
	var results []entity.MonthlySumItem
	err := r.db.Model(&entity.Expense{}).
		Select("MONTH(tanggal) as month, SUM(nominal) as total").
		Where("user_id = ? AND YEAR(tanggal) = ?", userID, year).
		Group("month").
		Order("month").
		Scan(&results).Error
	return results, err
}

func (r *expenseRepository) GetYearlySum(userID uint) ([]entity.YearlySumItem, error) {
	var results []entity.YearlySumItem
	err := r.db.Model(&entity.Expense{}).
		Select("YEAR(tanggal) as year, SUM(nominal) as total").
		Where("user_id = ?").
		Group("year").
		Order("year").
		Scan(&results).Error
	return results, err
}

func (r *expenseRepository) GetExpensesByCategory(userID uint, month, year int) ([]entity.CategorySumItem, error) {
	var results []entity.CategorySumItem
	err := r.db.Table("expenses").
		Select("expenses.category_id, categories.name, SUM(expenses.nominal) as total, categories.color").
		Joins("join categories on categories.id = expenses.category_id").
		Where("expenses.user_id = ? AND MONTH(expenses.tanggal) = ? AND YEAR(expenses.tanggal) = ?", userID, month, year).
		Group("expenses.category_id, categories.name, categories.color").
		Scan(&results).Error
	return results, err
}
