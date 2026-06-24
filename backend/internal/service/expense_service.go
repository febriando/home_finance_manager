package service

import (
	"errors"
	"fmt"
	"time"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/repository"
)

type ExpenseService interface {
	Create(userID uint, req dto.ExpenseRequest) (*dto.ExpenseResponse, error)
	FindByID(id uint, userID uint) (*dto.ExpenseResponse, error)
	FindAll(userID uint, search string, categoryID uint, startDate, endDate string, page, limit int) ([]dto.ExpenseResponse, int64, error)
	Update(id uint, userID uint, req dto.ExpenseRequest) (*dto.ExpenseResponse, error)
	Delete(id uint, userID uint) error
}

type expenseService struct {
	expenseRepo  repository.ExpenseRepository
	categoryRepo repository.CategoryRepository
	budgetRepo   repository.BudgetRepository
	notifRepo    repository.NotificationRepository
}

func NewExpenseService(
	expenseRepo repository.ExpenseRepository,
	categoryRepo repository.CategoryRepository,
	budgetRepo repository.BudgetRepository,
	notifRepo repository.NotificationRepository,
) ExpenseService {
	return &expenseService{
		expenseRepo:  expenseRepo,
		categoryRepo: categoryRepo,
		budgetRepo:   budgetRepo,
		notifRepo:    notifRepo,
	}
}

func (s *expenseService) Create(userID uint, req dto.ExpenseRequest) (*dto.ExpenseResponse, error) {
	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	parsedDate, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	expense := &entity.Expense{
		UserID:           userID,
		CategoryID:       req.CategoryID,
		Nominal:          req.Nominal,
		Tanggal:          parsedDate,
		MetodePembayaran: req.MetodePembayaran,
		Catatan:          req.Catatan,
	}

	err = s.expenseRepo.Create(expense)
	if err != nil {
		return nil, err
	}

	expense.Category = *cat

	// Check monthly budget warnings
	s.checkBudgetThreshold(userID, req.CategoryID, cat.Name, parsedDate.Month(), parsedDate.Year())

	return toExpenseResponse(expense), nil
}

func (s *expenseService) FindByID(id uint, userID uint) (*dto.ExpenseResponse, error) {
	exp, err := s.expenseRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if exp.UserID != userID {
		return nil, errors.New("unauthorized access to expense")
	}
	return toExpenseResponse(exp), nil
}

func (s *expenseService) FindAll(userID uint, search string, categoryID uint, startDate, endDate string, page, limit int) ([]dto.ExpenseResponse, int64, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}
	offset := (page - 1) * limit

	expenses, total, err := s.expenseRepo.FindAll(userID, search, categoryID, startDate, endDate, limit, offset)
	if err != nil {
		return nil, 0, err
	}

	res := make([]dto.ExpenseResponse, len(expenses))
	for i, exp := range expenses {
		res[i] = *toExpenseResponse(&exp)
	}

	return res, total, nil
}

func (s *expenseService) Update(id uint, userID uint, req dto.ExpenseRequest) (*dto.ExpenseResponse, error) {
	exp, err := s.expenseRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if exp.UserID != userID {
		return nil, errors.New("unauthorized access to expense")
	}

	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	parsedDate, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	exp.CategoryID = req.CategoryID
	exp.Nominal = req.Nominal
	exp.Tanggal = parsedDate
	exp.MetodePembayaran = req.MetodePembayaran
	exp.Catatan = req.Catatan

	err = s.expenseRepo.Update(exp)
	if err != nil {
		return nil, err
	}

	exp.Category = *cat

	// Check monthly budget warnings
	s.checkBudgetThreshold(userID, req.CategoryID, cat.Name, parsedDate.Month(), parsedDate.Year())

	return toExpenseResponse(exp), nil
}

func (s *expenseService) Delete(id uint, userID uint) error {
	exp, err := s.expenseRepo.FindByID(id)
	if err != nil {
		return err
	}
	if exp.UserID != userID {
		return errors.New("unauthorized access to expense")
	}
	return s.expenseRepo.Delete(id)
}

func (s *expenseService) checkBudgetThreshold(userID uint, categoryID uint, categoryName string, month time.Month, year int) {
	// 1. Get Category Budget for this month
	budget, err := s.budgetRepo.FindByCategoryAndMonth(userID, categoryID, int(month), year)
	if err != nil || budget == nil {
		return // No budget configured
	}

	// 2. Get total expenses for this category this month
	categoriesSpent, err := s.expenseRepo.GetExpensesByCategory(userID, int(month), year)
	if err != nil {
		return
	}

	var currentSpent float64 = 0.0
	for _, stat := range categoriesSpent {
		if stat.CategoryID == categoryID {
			currentSpent = stat.Total
			break
		}
	}

	// 3. Compare current spent to budget limits
	if currentSpent >= budget.Nominal {
		// Over budget alert
		_ = s.notifRepo.Create(&entity.Notification{
			UserID:  userID,
			Title:   "Budget Overlimit!",
			Message: fmt.Sprintf("Pengeluaran Anda untuk kategori %s telah melebihi budget bulanan Rp%.2f (Terpakai: Rp%.2f).", categoryName, budget.Nominal, currentSpent),
			Type:    "budget_warning",
		})
	} else if currentSpent >= (budget.Nominal * 0.9) {
		// 90% budget warning
		_ = s.notifRepo.Create(&entity.Notification{
			UserID:  userID,
			Title:   "Budget Hampir Habis!",
			Message: fmt.Sprintf("Pengeluaran Anda untuk kategori %s telah mencapai 90%% dari budget bulanan Rp%.2f (Terpakai: Rp%.2f).", categoryName, budget.Nominal, currentSpent),
			Type:    "budget_warning",
		})
	}
}

func toExpenseResponse(exp *entity.Expense) *dto.ExpenseResponse {
	return &dto.ExpenseResponse{
		ID:               exp.ID,
		UserID:           exp.UserID,
		Category:         *toCategoryResponse(&exp.Category),
		Nominal:          exp.Nominal,
		Tanggal:          exp.Tanggal,
		MetodePembayaran: exp.MetodePembayaran,
		Catatan:          exp.Catatan,
		CreatedAt:        exp.CreatedAt,
		UpdatedAt:        exp.UpdatedAt,
	}
}
