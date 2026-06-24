package service

import (
	"errors"
	"fmt"
	"time"

	"backend/internal/dto"
	"backend/internal/entity"
	"backend/internal/repository"
)

type SavingService interface {
	Create(userID uint, req dto.SavingRequest) (*dto.SavingResponse, error)
	FindByID(id uint, userID uint) (*dto.SavingResponse, error)
	FindByUserID(userID uint) ([]dto.SavingResponse, error)
	Update(id uint, userID uint, req dto.SavingRequest) (*dto.SavingResponse, error)
	Delete(id uint, userID uint) error
}

type savingService struct {
	savingRepo repository.SavingRepository
	notifRepo  repository.NotificationRepository
}

func NewSavingService(savingRepo repository.SavingRepository, notifRepo repository.NotificationRepository) SavingService {
	return &savingService{
		savingRepo: savingRepo,
		notifRepo:  notifRepo,
	}
}

func (s *savingService) Create(userID uint, req dto.SavingRequest) (*dto.SavingResponse, error) {
	deadline, err := time.Parse("2006-01-02", req.Deadline)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	saving := &entity.Saving{
		UserID:        userID,
		NamaTarget:    req.NamaTarget,
		TargetNominal: req.TargetNominal,
		Terkumpul:     req.Terkumpul,
		Deadline:      deadline,
	}

	err = s.savingRepo.Create(saving)
	if err != nil {
		return nil, err
	}

	s.checkGoalReached(userID, saving.NamaTarget, saving.Terkumpul, saving.TargetNominal)

	return toSavingResponse(saving), nil
}

func (s *savingService) FindByID(id uint, userID uint) (*dto.SavingResponse, error) {
	saving, err := s.savingRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if saving.UserID != userID {
		return nil, errors.New("unauthorized access to saving goal")
	}
	return toSavingResponse(saving), nil
}

func (s *savingService) FindByUserID(userID uint) ([]dto.SavingResponse, error) {
	savings, err := s.savingRepo.FindByUserID(userID)
	if err != nil {
		return nil, err
	}

	res := make([]dto.SavingResponse, len(savings))
	for i, sv := range savings {
		res[i] = *toSavingResponse(&sv)
	}
	return res, nil
}

func (s *savingService) Update(id uint, userID uint, req dto.SavingRequest) (*dto.SavingResponse, error) {
	saving, err := s.savingRepo.FindByID(id)
	if err != nil {
		return nil, err
	}
	if saving.UserID != userID {
		return nil, errors.New("unauthorized access to saving goal")
	}

	deadline, err := time.Parse("2006-01-02", req.Deadline)
	if err != nil {
		return nil, errors.New("invalid date format, must be YYYY-MM-DD")
	}

	previouslyReached := saving.Terkumpul >= saving.TargetNominal

	saving.NamaTarget = req.NamaTarget
	saving.TargetNominal = req.TargetNominal
	saving.Terkumpul = req.Terkumpul
	saving.Deadline = deadline

	err = s.savingRepo.Update(saving)
	if err != nil {
		return nil, err
	}

	if !previouslyReached {
		s.checkGoalReached(userID, saving.NamaTarget, saving.Terkumpul, saving.TargetNominal)
	}

	return toSavingResponse(saving), nil
}

func (s *savingService) Delete(id uint, userID uint) error {
	saving, err := s.savingRepo.FindByID(id)
	if err != nil {
		return err
	}
	if saving.UserID != userID {
		return errors.New("unauthorized access to saving goal")
	}
	return s.savingRepo.Delete(id)
}

func (s *savingService) checkGoalReached(userID uint, goalName string, current, target float64) {
	if current >= target {
		_ = s.notifRepo.Create(&entity.Notification{
			UserID:  userID,
			Title:   "Target Tabungan Tercapai!",
			Message: fmt.Sprintf("Selamat! Target tabungan Anda '%s' sebesar Rp%.2f telah tercapai.", goalName, target),
			Type:    "target_reached",
		})
	}
}

func toSavingResponse(s *entity.Saving) *dto.SavingResponse {
	progress := 0.0
	if s.TargetNominal > 0 {
		progress = (s.Terkumpul / s.TargetNominal) * 100
	}
	return &dto.SavingResponse{
		ID:            s.ID,
		UserID:        s.UserID,
		NamaTarget:    s.NamaTarget,
		TargetNominal: s.TargetNominal,
		Terkumpul:     s.Terkumpul,
		Deadline:      s.Deadline,
		Progress:      progress,
		CreatedAt:     s.CreatedAt,
		UpdatedAt:     s.UpdatedAt,
	}
}
