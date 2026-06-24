package service

import (
	"errors"
	"time"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/repository"
)

type IncomeService interface {
	Create(userID uint, req dto.IncomeRequest) (*dto.IncomeResponse, error)
	FindByID(id uint, userID uint) (*dto.IncomeResponse, error)
	FindAll(userID uint, search string, categoryID uint, startDate, endDate string, page, limit int) ([]dto.IncomeResponse, int64, error)
	Update(id uint, userID uint, req dto.IncomeRequest) (*dto.IncomeResponse, error)
	Delete(id uint, userID uint) error
}

type incomeService struct {
	incomeRepo   repository.IncomeRepository
	categoryRepo repository.CategoryRepository
}

func NewIncomeService(incomeRepo repository.IncomeRepository, categoryRepo repository.CategoryRepository) IncomeService {
	return &incomeService{
		incomeRepo:   incomeRepo,
		categoryRepo: categoryRepo,
	}
}

func (s *incomeService) Create(userID uint, req dto.IncomeRequest) (*dto.IncomeResponse, error) {
	// Verify category exists and belongs to user
	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	parsedDate, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	income := &entity.Income{
		UserID:     userID,
		CategoryID: req.CategoryID,
		Nominal:    req.Nominal,
		Tanggal:    parsedDate,
		Catatan:    req.Catatan,
	}

	err = s.incomeRepo.Create(income)
	if err != nil {
		return nil, err
	}

	// Fetch category again to preload it
	income.Category = *cat

	return toIncomeResponse(income), nil
}

func (s *incomeService) FindByID(id uint, userID uint) (*dto.IncomeResponse, error) {
	inc, err := s.incomeRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if inc.UserID != userID {
		return nil, errors.New("unauthorized access to income")
	}
	return toIncomeResponse(inc), nil
}

func (s *incomeService) FindAll(userID uint, search string, categoryID uint, startDate, endDate string, page, limit int) ([]dto.IncomeResponse, int64, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}
	offset := (page - 1) * limit

	incomes, total, err := s.incomeRepo.FindAll(userID, search, categoryID, startDate, endDate, limit, offset)
	if err != nil {
		return nil, 0, err
	}

	res := make([]dto.IncomeResponse, len(incomes))
	for i, inc := range incomes {
		res[i] = *toIncomeResponse(&inc)
	}

	return res, total, nil
}

func (s *incomeService) Update(id uint, userID uint, req dto.IncomeRequest) (*dto.IncomeResponse, error) {
	inc, err := s.incomeRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if inc.UserID != userID {
		return nil, errors.New("unauthorized access to income")
	}

	cat, err := s.categoryRepo.FindByID(req.CategoryID)
	if err != nil || cat.UserID != userID {
		return nil, errors.New("invalid category_id")
	}

	parsedDate, err := time.Parse("2006-01-02", req.Tanggal)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	inc.CategoryID = req.CategoryID
	inc.Nominal = req.Nominal
	inc.Tanggal = parsedDate
	inc.Catatan = req.Catatan

	err = s.incomeRepo.Update(inc)
	if err != nil {
		return nil, err
	}

	inc.Category = *cat

	return toIncomeResponse(inc), nil
}

func (s *incomeService) Delete(id uint, userID uint) error {
	inc, err := s.incomeRepo.FindByID(id)
	if err != nil {
		return err
	}
	if inc.UserID != userID {
		return errors.New("unauthorized access to income")
	}
	return s.incomeRepo.Delete(id)
}

func toIncomeResponse(inc *entity.Income) *dto.IncomeResponse {
	return &dto.IncomeResponse{
		ID:        inc.ID,
		UserID:    inc.UserID,
		Category:  *toCategoryResponse(&inc.Category),
		Nominal:   inc.Nominal,
		Tanggal:   inc.Tanggal,
		Catatan:   inc.Catatan,
		CreatedAt: inc.CreatedAt,
		UpdatedAt: inc.UpdatedAt,
	}
}
