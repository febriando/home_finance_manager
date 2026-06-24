package service

import (
	"errors"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/repository"
)

type CategoryService interface {
	Create(userID uint, req dto.CategoryRequest) (*dto.CategoryResponse, error)
	FindByID(id uint, userID uint) (*dto.CategoryResponse, error)
	FindByUserID(userID uint) ([]dto.CategoryResponse, error)
	Update(id uint, userID uint, req dto.CategoryRequest) (*dto.CategoryResponse, error)
	Delete(id uint, userID uint) error
}

type categoryService struct {
	categoryRepo repository.CategoryRepository
}

func NewCategoryService(categoryRepo repository.CategoryRepository) CategoryService {
	return &categoryService{categoryRepo: categoryRepo}
}

func (s *categoryService) Create(userID uint, req dto.CategoryRequest) (*dto.CategoryResponse, error) {
	category := &entity.Category{
		UserID: userID,
		Name:   req.Name,
		Type:   req.Type,
		Icon:   req.Icon,
		Color:  req.Color,
	}

	err := s.categoryRepo.Create(category)
	if err != nil {
		return nil, err
	}

	return toCategoryResponse(category), nil
}

func (s *categoryService) FindByID(id uint, userID uint) (*dto.CategoryResponse, error) {
	cat, err := s.categoryRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if cat.UserID != userID {
		return nil, errors.New("unauthorized access to category")
	}
	return toCategoryResponse(cat), nil
}

func (s *categoryService) FindByUserID(userID uint) ([]dto.CategoryResponse, error) {
	cats, err := s.categoryRepo.FindByUserID(userID)
	if err != nil {
		return nil, err
	}

	res := make([]dto.CategoryResponse, len(cats))
	for i, c := range cats {
		res[i] = *toCategoryResponse(&c)
	}
	return res, nil
}

func (s *categoryService) Update(id uint, userID uint, req dto.CategoryRequest) (*dto.CategoryResponse, error) {
	cat, err := s.categoryRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if cat.UserID != userID {
		return nil, errors.New("unauthorized access to category")
	}

	cat.Name = req.Name
	cat.Type = req.Type
	cat.Icon = req.Icon
	cat.Color = req.Color

	err = s.categoryRepo.Update(cat)
	if err != nil {
		return nil, err
	}

	return toCategoryResponse(cat), nil
}

func (s *categoryService) Delete(id uint, userID uint) error {
	cat, err := s.categoryRepo.FindByID(id)
	if err != nil {
		return err
	}
	if cat.UserID != userID {
		return errors.New("unauthorized access to category")
	}
	return s.categoryRepo.Delete(id)
}

func toCategoryResponse(c *entity.Category) *dto.CategoryResponse {
	return &dto.CategoryResponse{
		ID:    c.ID,
		Name:  c.Name,
		Type:  c.Type,
		Icon:  c.Icon,
		Color: c.Color,
	}
}
