package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"net"

	"backend/config"
	"backend/database"
	"backend/internal/handler"
	"backend/internal/repository"
	"backend/internal/routes"
	"backend/internal/service"
	"backend/migrations"
)

func main() {
	// Initialize configurations
	config.LoadConfig()

	// Connect to Database
	database.ConnectDB()

	// Auto Migration
	migrations.AutoMigrate(database.DB)

	// Ensure upload storage directory exists
	err := os.MkdirAll("storage/uploads", os.ModePerm)
	if err != nil {
		log.Fatalf("Failed to create storage upload directory: %v", err)
	}

	// Initialize Repositories
	userRepo := repository.NewUserRepository(database.DB)
	categoryRepo := repository.NewCategoryRepository(database.DB)
	incomeRepo := repository.NewIncomeRepository(database.DB)
	expenseRepo := repository.NewExpenseRepository(database.DB)
	budgetRepo := repository.NewBudgetRepository(database.DB)
	savingRepo := repository.NewSavingRepository(database.DB)
	notifRepo := repository.NewNotificationRepository(database.DB)

	// Initialize Services
	mailService := service.NewMailService()
	authService := service.NewAuthService(userRepo, mailService)
	categoryService := service.NewCategoryService(categoryRepo)
	incomeService := service.NewIncomeService(incomeRepo, categoryRepo)
	expenseService := service.NewExpenseService(expenseRepo, categoryRepo, budgetRepo, notifRepo)
	budgetService := service.NewBudgetService(budgetRepo, expenseRepo, categoryRepo)
	savingService := service.NewSavingService(savingRepo, notifRepo)
	dashboardService := service.NewDashboardService(incomeRepo, expenseRepo, budgetRepo, categoryRepo)

	// Initialize Handlers
	authHandler := handler.NewAuthHandler(authService)
	categoryHandler := handler.NewCategoryHandler(categoryService)
	incomeHandler := handler.NewIncomeHandler(incomeService)
	expenseHandler := handler.NewExpenseHandler(expenseService)
	budgetHandler := handler.NewBudgetHandler(budgetService)
	savingHandler := handler.NewSavingHandler(savingService)
	dashboardHandler := handler.NewDashboardHandler(dashboardService)
	adminHandler := handler.NewAdminHandler()

	// Setup Router
	router := routes.SetupRouter(
		authHandler,
		categoryHandler,
		incomeHandler,
		expenseHandler,
		budgetHandler,
		savingHandler,
		dashboardHandler,
		adminHandler,
	)

	// Configure HTTP Server
	srv := &http.Server{
		Addr:    ":" + config.AppConfig.Port,
		Handler: router,
	}

	// Start server in a goroutine
	go func() {
		addrs, err := net.InterfaceAddrs()
		if err == nil {
			for _, addr := range addrs {
				if ipnet, ok := addr.(*net.IPNet); ok &&
					!ipnet.IP.IsLoopback() &&
					!ipnet.IP.IsLinkLocalUnicast() && // Menyaring IP 169.254.x.x
					ipnet.IP.To4() != nil {
					log.Printf("Server running at: http://%s:%s",
						ipnet.IP.String(),
						config.AppConfig.Port)
				}
			}
		}

		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("listen: %v", err)
		}
	}()

	log.Printf("Server is running on port %s", config.AppConfig.Port)

	// Listen for the interrupt signal
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("Shutting down server gracefully...")

	// The context is used to inform the server it has 5 seconds to finish
	// the request it is currently handling
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := srv.Shutdown(ctx); err != nil {
		log.Fatal("Server forced to shutdown:", err)
	}

	// Close database resources
	sqlDB, err := database.DB.DB()
	if err == nil {
		_ = sqlDB.Close()
		log.Println("Database connection closed successfully.")
	}

	log.Println("Server exited gracefully.")
}
