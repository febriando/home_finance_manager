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
	adminHandler *handler.AdminHandler,
) *gin.Engine {
	r := gin.New()

	// Global Middlewares
	r.Use(gin.Logger())
	r.Use(gin.Recovery())
	r.Use(middleware.CORSMiddleware())

	// Serve static upload directory
	r.Static("/uploads", "./storage/uploads")

	r.GET("/privacy", func(c *gin.Context) {
		privacyHTML := `<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kebijakan Privasi - FamilyKas</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 800px;
            margin: 0 auto;
            padding: 40px 20px;
            background-color: #f8f9fa;
        }
        .container {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 8px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            border: 1px solid #e2e8f0;
        }
        h1 {
            color: #0f2c59;
            font-size: 2.5rem;
            margin-bottom: 20px;
            border-bottom: 2px solid #0f2c59;
            padding-bottom: 10px;
        }
        h2 {
            color: #4f709c;
            font-size: 1.5rem;
            margin-top: 30px;
            margin-bottom: 15px;
        }
        p, li {
            font-size: 1rem;
            color: #4a5568;
        }
        ul {
            padding-left: 20px;
        }
        .footer {
            margin-top: 50px;
            text-align: center;
            font-size: 0.85rem;
            color: #a0aec0;
            border-top: 1px solid #e2e8f0;
            padding-top: 20px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Kebijakan Privasi FamilyKas</h1>
        <p>Terakhir diperbarui: 6 Juli 2026</p>
        
        <p>Kebijakan Privasi ini menjelaskan bagaimana kami mengumpulkan, menggunakan, dan melindungi informasi Anda saat menggunakan aplikasi <strong>FamilyKas</strong> (layanan manajemen keuangan keluarga).</p>

        <h2>1. Informasi yang Kami Kumpulkan</h2>
        <p>Untuk menjalankan aplikasi ini dengan baik, kami hanya mengumpulkan data dasar yang Anda masukkan secara sukarela, yaitu:</p>
        <ul>
            <li><strong>Informasi Akun</strong>: Nama dan alamat email saat Anda melakukan registrasi.</li>
            <li><strong>Data Transaksi Keuangan</strong>: Data pencatatan pengeluaran, pemasukan, anggaran (budget), serta tabungan yang Anda masukkan ke dalam aplikasi.</li>
        </ul>

        <h2>2. Penggunaan Informasi Anda</h2>
        <p>Kami menggunakan data yang dikumpulkan hanya untuk tujuan operasional internal aplikasi:</p>
        <ul>
            <li>Memproses login dan memvalidasi keamanan akses akun Anda.</li>
            <li>Menyimpan dan menampilkan catatan keuangan pribadi Anda dalam bentuk dashboard dan laporan.</li>
            <li>Menyinkronkan data antara database lokal HP dengan server VPS Anda.</li>
        </ul>

        <h2>3. Keamanan Data</h2>
        <p>Kami sangat menjaga keamanan data Anda:</p>
        <ul>
            <li>Semua password akun dienkripsi secara aman menggunakan hashing satu arah (bcrypt) sebelum disimpan di database.</li>
            <li>Semua lalu lintas data antara aplikasi HP dan server dienkripsi menggunakan protokol HTTPS (SSL).</li>
            <li>Data Anda disimpan di server database VPS pribadi Anda dan tidak dibagikan kepada pihak ketiga manapun.</li>
        </ul>

        <h2>4. Penghapusan Akun dan Data (Account Deletion Request)</h2>
        <p>Anda memiliki kontrol penuh atas data Anda. Jika Anda ingin mengajukan permohonan penghapusan akun beserta seluruh data transaksi terkait secara permanen dari sistem kami, silakan hubungi kami melalui email di <strong>admin@fmanik.com</strong>.</p>
        <p>Setelah permintaan kami terima, seluruh data pribadi Anda (Nama, Email) beserta seluruh catatan transaksi keuangan Anda akan dihapus secara permanen dari database aktif kami dalam waktu maksimal 7 hari kerja. Tidak ada data yang akan disimpan atau ditahan setelah proses penghapusan selesai.</p>

        <h2>5. Kontak Kami</h2>
        <p>Jika Anda memiliki pertanyaan tentang Kebijakan Privasi ini, silakan hubungi kami melalui domain administrasi kami di <strong>fmanik.com</strong>.</p>

        <div class="footer">
            &copy; 2026 FamilyKas. All rights reserved.
        </div>
    </div>
</body>
</html>`
		c.Data(200, "text/html; charset=utf-8", []byte(privacyHTML))
	})

	api := r.Group("/api/v1")
	{
		// Auth routes
		auth := api.Group("/auth")
		{
			auth.POST("/register", authHandler.Register)
			auth.POST("/login", authHandler.Login)
			auth.POST("/refresh", authHandler.RefreshToken)
			auth.POST("/google", authHandler.GoogleLogin)
			auth.GET("/verify-email", authHandler.VerifyEmail)
		}

		// Admin routes (CMS dashboard backend)
		admin := api.Group("/admin")
		admin.Use(middleware.AuthMiddleware(), middleware.RoleMiddleware("superadmin"))
		{
			admin.GET("/stats", adminHandler.GetStats)
			admin.GET("/users", adminHandler.ListUsers)
			admin.POST("/users/:id/role", adminHandler.ChangeUserRole)
			admin.GET("/smtp", adminHandler.GetSMTPSettings)
			admin.POST("/smtp", adminHandler.SaveSMTPSettings)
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
			protected.POST("/auth/resend-verification", authHandler.ResendVerification)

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
