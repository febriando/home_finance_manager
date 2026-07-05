package routes

import (
	"backend/internal/handler"
	"backend/internal/middleware"

	"github.com/gin-gonic/gin"
)

func SetupRouter(
	authHandler *handler.AuthHandler,
	categoryHandler *handler.CategoryHandler,
	incomeHandler *handler.IncomeHandler,
	expenseHandler *handler.ExpenseHandler,
	budgetHandler *handler.BudgetHandler,
	savingHandler *handler.SavingHandler,
	dashboardHandler *handler.DashboardHandler,
) *gin.Engine {
	r := gin.New()

	// Global Middlewares
	r.Use(gin.Logger())
	r.Use(gin.Recovery())
	r.Use(middleware.CORSMiddleware())

	// Serve static upload directory
	r.Static("/uploads", "./storage/uploads")

	api := r.Group("/api/v1")
	{
		// Auth routes
		auth := api.Group("/auth")
		{
			auth.POST("/register", authHandler.Register)
			auth.POST("/login", authHandler.Login)
			auth.POST("/refresh", authHandler.RefreshToken)
		}

		// Protected routes
		protected := api.Group("")
		protected.Use(middleware.AuthMiddleware())
		{
			// Profile
			protected.GET("/profile", authHandler.GetProfile)
			protected.PUT("/profile", authHandler.UpdateProfile)
			protected.PUT("/profile/password", authHandler.ChangePassword)
			protected.POST("/profile/avatar", authHandler.UploadAvatar)

			// Dashboard & Reports
			protected.GET("/dashboard", dashboardHandler.GetDashboard)
			protected.GET("/reports", dashboardHandler.GetReport)
			protected.GET("/reports/export/pdf", dashboardHandler.ExportPDF)
			protected.GET("/reports/export/excel", dashboardHandler.ExportExcel)

			// Categories
			protected.POST("/categories", categoryHandler.Create)
			protected.GET("/categories", categoryHandler.FindAll)
			protected.GET("/categories/:id", categoryHandler.FindByID)
			protected.PUT("/categories/:id", categoryHandler.Update)
			protected.DELETE("/categories/:id", categoryHandler.Delete)

			// Incomes
			protected.POST("/incomes", incomeHandler.Create)
			protected.GET("/incomes", incomeHandler.FindAll)
			protected.GET("/incomes/:id", incomeHandler.FindByID)
			protected.PUT("/incomes/:id", incomeHandler.Update)
			protected.DELETE("/incomes/:id", incomeHandler.Delete)

			// Expenses
			protected.POST("/expenses", expenseHandler.Create)
			protected.GET("/expenses", expenseHandler.FindAll)
			protected.GET("/expenses/:id", expenseHandler.FindByID)
			protected.PUT("/expenses/:id", expenseHandler.Update)
			protected.DELETE("/expenses/:id", expenseHandler.Delete)

			// Budgets
			protected.POST("/budgets", budgetHandler.Create)
			protected.GET("/budgets", budgetHandler.FindAll)
			protected.GET("/budgets/:id", budgetHandler.FindByID)
			protected.PUT("/budgets/:id", budgetHandler.Update)
			protected.DELETE("/budgets/:id", budgetHandler.Delete)
			protected.GET("/budgets/progress", budgetHandler.GetProgress)

			// Savings
			protected.POST("/savings", savingHandler.Create)
			protected.GET("/savings", savingHandler.FindAll)
			protected.GET("/savings/:id", savingHandler.FindByID)
			protected.PUT("/savings/:id", savingHandler.Update)
			protected.DELETE("/savings/:id", savingHandler.Delete)
		}
	}

	return r
}
