package service

import (
	"errors"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/repository"
)

type BudgetService interface {
	Create(userID uint, req dto.BudgetRequest) (*dto.BudgetResponse, error)
	FindByID(id uint, userID uint) (*dto.BudgetResponse, error)
	FindByUserIDAndMonth(userID uint, month, year int) ([]dto.BudgetResponse, error)
	Update(id uint, userID uint, req dto.BudgetRequest) (*dto.BudgetResponse, error)
	Delete(id uint, userID uint) error
	GetProgress(userID uint, month, year int) ([]dto.BudgetProgressResponse, error)
}

type budgetService struct {
	budgetRepo   repository.BudgetRepository
	expenseRepo  repository.ExpenseRepository
	categoryRepo repository.CategoryRepository
}

func NewBudgetService(
	budgetRepo repository.BudgetRepository,
	expenseRepo repository.ExpenseRepository,
	categoryRepo repository.CategoryRepository,
) BudgetService {
	return &budgetService{
		budgetRepo:   budgetRepo,
		expenseRepo:  expenseRepo,
		categoryRepo: categoryRepo,
	}
}

func (s *budgetService) Create(userID uint, req dto.BudgetRequest) (*dto.BudgetResponse, error) {
	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	// Verify if budget already exists for this category/month/year
	existing, _ := s.budgetRepo.FindByCategoryAndMonth(userID, req.CategoryID, req.Bulan, req.Tahun)
	if existing != nil {
		return nil, errors.New("budget for this category and period already exists")
	}

	budget := &entity.Budget{
		UserID:     userID,
		CategoryID: req.CategoryID,
		Nominal:    req.Nominal,
		Bulan:      req.Bulan,
		Tahun:      req.Tahun,
	}

	err = s.budgetRepo.Create(budget)
	if err != nil {
		return nil, err
	}

	budget.Category = *cat
	return toBudgetResponse(budget), nil
}

func (s *budgetService) FindByID(id uint, userID uint) (*dto.BudgetResponse, error) {
	bgt, err := s.budgetRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if bgt.UserID != userID {
		return nil, errors.New("unauthorized access to budget")
	}
	return toBudgetResponse(bgt), nil
}

func (s *budgetService) FindByUserIDAndMonth(userID uint, month, year int) ([]dto.BudgetResponse, error) {
	bgts, err := s.budgetRepo.FindByUserIDAndMonth(userID, month, year)
	if err != nil {
		return nil, err
	}

	res := make([]dto.BudgetResponse, len(bgts))
	for i, b := range bgts {
		res[i] = *toBudgetResponse(&b)
	}
	return res, nil
}

func (s *budgetService) Update(id uint, userID uint, req dto.BudgetRequest) (*dto.BudgetResponse, error) {
	bgt, err := s.budgetRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if bgt.UserID != userID {
		return nil, errors.New("unauthorized access to budget")
	}

	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	bgt.CategoryID = req.CategoryID
	bgt.Nominal = req.Nominal
	bgt.Bulan = req.Bulan
	bgt.Tahun = req.Tahun

	err = s.budgetRepo.Update(bgt)
	if err != nil {
		return nil, err
	}

	bgt.Category = *cat
	return toBudgetResponse(bgt), nil
}

func (s *budgetService) Delete(id uint, userID uint) error {
	bgt, err := s.budgetRepo.FindByID(id)
	if err != nil {
		return err
	}
	if bgt.UserID != userID {
		return errors.New("unauthorized access to budget")
	}
	return s.budgetRepo.Delete(id)
}

func (s *budgetService) GetProgress(userID uint, month, year int) ([]dto.BudgetProgressResponse, error) {
	budgets, err := s.budgetRepo.FindByUserIDAndMonth(userID, month, year)
	if err != nil {
		return nil, err
	}

	expensesByCategory, err := s.expenseRepo.GetExpensesByCategory(userID, month, year)
	if err != nil {
		return nil, err
	}

	// Create mapping of categoryID to expense total
	expenseMap := make(map[uint]float64)
	for _, exp := range expensesByCategory {
		expenseMap[exp.CategoryID] = exp.Total
	}

	res := make([]dto.BudgetProgressResponse, len(budgets))
	for i, bgt := range budgets {
		spent := expenseMap[bgt.CategoryID]
		remaining := bgt.Nominal - spent
		progress := 0.0
		if bgt.Nominal > 0 {
			progress = (spent / bgt.Nominal) * 100
		}

		res[i] = dto.BudgetProgressResponse{
			CategoryID: bgt.CategoryID,
			Category:   *toCategoryResponse(&bgt.Category),
			Limit:      bgt.Nominal,
			Spent:      spent,
			Remaining:  remaining,
			Progress:   progress,
		}
	}

	return res, nil
}

func toBudgetResponse(b *entity.Budget) *dto.BudgetResponse {
	return &dto.BudgetResponse{
		ID:        b.ID,
		UserID:    b.UserID,
		Category:  *toCategoryResponse(&b.Category),
		Nominal:   b.Nominal,
		Bulan:     b.Bulan,
		Tahun:     b.Tahun,
		CreatedAt: b.CreatedAt,
		UpdatedAt: b.UpdatedAt,
	}
}
