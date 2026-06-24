package repository

import (
	"time"

	"backend/internal/entity"

	"gorm.io/gorm"
)

type IncomeRepository interface {
	Create(income *entity.Income) error
	FindByID(id uint) (*entity.Income, error)
	FindAll(userID uint, search string, categoryID uint, startDate, endDate string, limit, offset int) ([]entity.Income, int64, error)
	Update(income *entity.Income) error
	Delete(id uint) error
	GetSumByUserID(userID uint) (float64, error)
	GetSumByUserIDAndMonth(userID uint, month, year int) (float64, error)
	GetWeeklySum(userID uint, start, end time.Time) ([]entity.WeeklySumItem, error)
	GetDailySum(userID uint, start, end time.Time) ([]entity.DailySumItem, error)
	GetMonthlySum(userID uint, year int) ([]entity.MonthlySumItem, error)
	GetYearlySum(userID uint) ([]entity.YearlySumItem, error)
}

type incomeRepository struct {
	db *gorm.DB
}

func NewIncomeRepository(db *gorm.DB) IncomeRepository {
	return &incomeRepository{db: db}
}

func (r *incomeRepository) Create(income *entity.Income) error {
	return r.db.Create(income).Error
}

func (r *incomeRepository) FindByID(id uint) (*entity.Income, error) {
	var income entity.Income
	err := r.db.Preload("Category").First(&income, id).Error
	if err != nil {
		return nil, err
	}
	return &income, nil
}

func (r *incomeRepository) FindAll(userID uint, search string, categoryID uint, startDate, endDate string, limit, offset int) ([]entity.Income, int64, error) {
	var incomes []entity.Income
	var total int64

	query := r.db.Model(&entity.Income{}).Where("user_id = ?", userID)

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

	err = query.Preload("Category").Order("tanggal desc, id desc").Limit(limit).Offset(offset).Find(&incomes).Error
	return incomes, total, err
}

func (r *incomeRepository) Update(income *entity.Income) error {
	return r.db.Save(income).Error
}

func (r *incomeRepository) Delete(id uint) error {
	return r.db.Delete(&entity.Income{}, id).Error
}

func (r *incomeRepository) GetSumByUserID(userID uint) (float64, error) {
	var sum float64
	err := r.db.Model(&entity.Income{}).Where("user_id = ?", userID).Select("COALESCE(SUM(nominal), 0)").Scan(&sum).Error
	return sum, err
}

func (r *incomeRepository) GetSumByUserIDAndMonth(userID uint, month, year int) (float64, error) {
	var sum float64
	err := r.db.Model(&entity.Income{}).Where("user_id = ? AND MONTH(tanggal) = ? AND YEAR(tanggal) = ?", userID, month, year).Select("COALESCE(SUM(nominal), 0)").Scan(&sum).Error
	return sum, err
}

func (r *incomeRepository) GetWeeklySum(userID uint, start, end time.Time) ([]entity.WeeklySumItem, error) {
	var results []entity.WeeklySumItem
	err := r.db.Model(&entity.Income{}).
		Select("WEEK(tanggal) as week_num, SUM(nominal) as total").
		Where("user_id = ? AND tanggal BETWEEN ? AND ?", userID, start, end).
		Group("week_num").
		Scan(&results).Error
	return results, err
}

func (r *incomeRepository) GetDailySum(userID uint, start, end time.Time) ([]entity.DailySumItem, error) {
	var results []entity.DailySumItem
	err := r.db.Model(&entity.Income{}).
		Select("tanggal as date, SUM(nominal) as total").
		Where("user_id = ? AND tanggal BETWEEN ? AND ?", userID, start, end).
		Group("tanggal").
		Order("tanggal").
		Scan(&results).Error
	return results, err
}

func (r *incomeRepository) GetMonthlySum(userID uint, year int) ([]entity.MonthlySumItem, error) {
	var results []entity.MonthlySumItem
	err := r.db.Model(&entity.Income{}).
		Select("MONTH(tanggal) as month, SUM(nominal) as total").
		Where("user_id = ? AND YEAR(tanggal) = ?", userID, year).
		Group("month").
		Order("month").
		Scan(&results).Error
	return results, err
}

func (r *incomeRepository) GetYearlySum(userID uint) ([]entity.YearlySumItem, error) {
	var results []entity.YearlySumItem
	err := r.db.Model(&entity.Income{}).
		Select("YEAR(tanggal) as year, SUM(nominal) as total").
		Where("user_id = ?").
		Group("year").
		Order("year").
		Scan(&results).Error
	return results, err
}
