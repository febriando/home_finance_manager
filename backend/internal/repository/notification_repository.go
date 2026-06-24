package repository

import (
	"backend/internal/entity"

	"gorm.io/gorm"
)

type NotificationRepository interface {
	Create(notif *entity.Notification) error
	FindByUserID(userID uint) ([]entity.Notification, error)
	MarkAsRead(id uint) error
}

type notificationRepository struct {
	db *gorm.DB
}

func NewNotificationRepository(db *gorm.DB) NotificationRepository {
	return &notificationRepository{db: db}
}

func (r *notificationRepository) Create(notif *entity.Notification) error {
	return r.db.Create(notif).Error
}

func (r *notificationRepository) FindByUserID(userID uint) ([]entity.Notification, error) {
	var notifications []entity.Notification
	err := r.db.Where("user_id = ?", userID).Order("created_at desc").Find(&notifications).Error
	return notifications, err
}

func (r *notificationRepository) MarkAsRead(id uint) error {
	return r.db.Model(&entity.Notification{}).Where("id = ?", id).Update("is_read", true).Error
}
