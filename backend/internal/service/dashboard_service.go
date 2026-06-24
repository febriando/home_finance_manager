package service

import (
	"sort"
	"time"

	"backend/internal/dto"
	"backend/internal/repository"
)

type DashboardService interface {
	GetDashboardData(userID uint) (*dto.DashboardResponse, error)
	GetReport(userID uint, reportType string, year int) (*dto.ReportResponse, error)
}

type dashboardService struct {
	incomeRepo   repository.IncomeRepository
	expenseRepo  repository.ExpenseRepository
	budgetRepo   repository.BudgetRepository
	categoryRepo repository.CategoryRepository
}

func NewDashboardService(
	incomeRepo repository.IncomeRepository,
	expenseRepo repository.ExpenseRepository,
	budgetRepo repository.BudgetRepository,
	categoryRepo repository.CategoryRepository,
) DashboardService {
	return &dashboardService{
		incomeRepo:   incomeRepo,
		expenseRepo:  expenseRepo,
		budgetRepo:   budgetRepo,
		categoryRepo: categoryRepo,
	}
}

func (s *dashboardService) GetDashboardData(userID uint) (*dto.DashboardResponse, error) {
	// 1. Calculate general balances
	totalIncome, err := s.incomeRepo.GetSumByUserID(userID)
	if err != nil {
		return nil, err
	}

	totalExpense, err := s.expenseRepo.GetSumByUserID(userID)
	if err != nil {
		return nil, err
	}

	totalSaldo := totalIncome - totalExpense

	// 2. Monthly Budget calculations
	now := time.Now()
	month := int(now.Month())
	year := now.Year()

	budgets, err := s.budgetRepo.FindByUserIDAndMonth(userID, month, year)
	if err != nil {
		return nil, err
	}

	var budgetBulan float64 = 0.0
	for _, bgt := range budgets {
		budgetBulan += bgt.Nominal
	}

	// Calculate spent on category budgets
	expensesByCategory, err := s.expenseRepo.GetExpensesByCategory(userID, month, year)
	if err != nil {
		return nil, err
	}

	// Create mapping of categoryID to expense total
	expenseMap := make(map[uint]float64)
	for _, exp := range expensesByCategory {
		expenseMap[exp.CategoryID] = exp.Total
	}

	var spentOnBudgets float64 = 0.0
	for _, bgt := range budgets {
		spentOnBudgets += expenseMap[bgt.CategoryID]
	}

	sisaBudget := budgetBulan - spentOnBudgets

	// 3. Chart Data (Daily Sum last 7 days)
	daysAgo7 := now.AddDate(0, 0, -6)
	dailyExpenses, err := s.expenseRepo.GetDailySum(userID, daysAgo7, now)
	if err != nil {
		return nil, err
	}

	dailyMap := make(map[string]float64)
	for _, day := range dailyExpenses {
		dailyMap[day.Date.Format("2006-01-02")] = day.Total
	}

	grafikHarian := make([]dto.ChartDataPoint, 7)
	for i := 0; i < 7; i++ {
		d := daysAgo7.AddDate(0, 0, i)
		dateStr := d.Format("2006-01-02")
		label := d.Format("02 Jan")
		grafikHarian[i] = dto.ChartDataPoint{
			Label: label,
			Value: dailyMap[dateStr],
		}
	}

	// 4. Chart Data (Monthly Sum current year)
	monthlyExpenses, err := s.expenseRepo.GetMonthlySum(userID, year)
	if err != nil {
		return nil, err
	}

	monthlyMap := make(map[int]float64)
	for _, m := range monthlyExpenses {
		monthlyMap[m.Month] = m.Total
	}

	monthsList := []string{"", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"}
	grafikBulanan := make([]dto.ChartDataPoint, 12)
	for i := 1; i <= 12; i++ {
		grafikBulanan[i-1] = dto.ChartDataPoint{
			Label: monthsList[i],
			Value: monthlyMap[i],
		}
	}

	// 5. Expense Category Breakdown
	var totalExpensesThisMonth float64 = 0.0
	for _, stat := range expensesByCategory {
		totalExpensesThisMonth += stat.Total
	}

	statistikPengeluaran := make([]dto.ExpenseCategoryStat, len(expensesByCategory))
	for i, stat := range expensesByCategory {
		pct := 0.0
		if totalExpensesThisMonth > 0 {
			pct = (stat.Total / totalExpensesThisMonth) * 100
		}
		statistikPengeluaran[i] = dto.ExpenseCategoryStat{
			CategoryID: stat.CategoryID,
			Name:       stat.Name,
			Nominal:    stat.Total,
			Percentage: pct,
			Color:      stat.Color,
		}
	}

	// 6. Recent Transactions Summary (fetch last 5 incomes & 5 expenses, merge & sort)
	incomes, _, err := s.incomeRepo.FindAll(userID, "", 0, "", "", 5, 0)
	if err != nil {
		return nil, err
	}
	expenses, _, err := s.expenseRepo.FindAll(userID, "", 0, "", "", 5, 0)
	if err != nil {
		return nil, err
	}

	recent := []dto.RecentTransaction{}
	for _, inc := range incomes {
		recent = append(recent, dto.RecentTransaction{
			ID:            inc.ID,
			Type:          "income",
			Category:      inc.Category.Name,
			CategoryIcon:  inc.Category.Icon,
			CategoryColor: inc.Category.Color,
			Nominal:       inc.Nominal,
			Tanggal:       inc.Tanggal,
			Catatan:       inc.Catatan,
		})
	}
	for _, exp := range expenses {
		recent = append(recent, dto.RecentTransaction{
			ID:            exp.ID,
			Type:          "expense",
			Category:      exp.Category.Name,
			CategoryIcon:  exp.Category.Icon,
			CategoryColor: exp.Category.Color,
			Nominal:       exp.Nominal,
			Tanggal:       exp.Tanggal,
			Catatan:       exp.Catatan,
		})
	}

	// Sort recent transaction descending by date
	sort.Slice(recent, func(i, j int) bool {
		return recent[i].Tanggal.After(recent[j].Tanggal)
	})

	// Slice down to 5 items max
	if len(recent) > 5 {
		recent = recent[:5]
	}

	return &dto.DashboardResponse{
		TotalSaldo:           totalSaldo,
		TotalPemasukan:       totalIncome,
		TotalPengeluaran:     totalExpense,
		BudgetBulan:          budgetBulan,
		SisaBudget:           sisaBudget,
		GrafikBulanan:        grafikBulanan,
		GrafikHarian:         grafikHarian,
		StatistikPengeluaran: statistikPengeluaran,
		RingkasanTransaksi:   recent,
	}, nil
}

func (s *dashboardService) GetReport(userID uint, reportType string, year int) (*dto.ReportResponse, error) {
	if year == 0 {
		year = time.Now().Year()
	}

	// Sum general for report
	var totalIncome, totalExpense float64
	var err error

	// We calculate total income & expense based on type
	switch reportType {
	case "monthly":
		incSumList, err := s.incomeRepo.GetMonthlySum(userID, year)
		if err != nil {
			return nil, err
		}
		expSumList, err := s.expenseRepo.GetMonthlySum(userID, year)
		if err != nil {
			return nil, err
		}

		incMap := make(map[int]float64)
		for _, v := range incSumList {
			incMap[v.Month] = v.Total
			totalIncome += v.Total
		}
		expMap := make(map[int]float64)
		for _, v := range expSumList {
			expMap[v.Month] = v.Total
			totalExpense += v.Total
		}

		monthsList := []string{"", "Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"}
		breakdown := make([]dto.MonthlyReportItem, 12)
		for i := 1; i <= 12; i++ {
			breakdown[i-1] = dto.MonthlyReportItem{
				Bulan:   monthsList[i],
				Income:  incMap[i],
				Expense: expMap[i],
			}
		}

		return &dto.ReportResponse{
			TotalIncome:  totalIncome,
			TotalExpense: totalExpense,
			NetSavings:   totalIncome - totalExpense,
			Breakdown:    breakdown,
		}, nil

	case "yearly":
		incSumList, err := s.incomeRepo.GetYearlySum(userID)
		if err != nil {
			return nil, err
		}
		expSumList, err := s.expenseRepo.GetYearlySum(userID)
		if err != nil {
			return nil, err
		}

		// Calculate total overall
		for _, v := range incSumList {
			totalIncome += v.Total
		}
		for _, v := range expSumList {
			totalExpense += v.Total
		}

		// Simple list breakdown
		type YearlyReportItem struct {
			Tahun   int     `json:"tahun"`
			Income  float64 `json:"income"`
			Expense float64 `json:"expense"`
		}
		yearsMap := make(map[int]*YearlyReportItem)
		for _, v := range incSumList {
			yearsMap[v.Year] = &YearlyReportItem{Tahun: v.Year, Income: v.Total}
		}
		for _, v := range expSumList {
			if item, exists := yearsMap[v.Year]; exists {
				item.Expense = v.Total
			} else {
				yearsMap[v.Year] = &YearlyReportItem{Tahun: v.Year, Expense: v.Total}
			}
		}

		breakdown := []YearlyReportItem{}
		for _, v := range yearsMap {
			breakdown = append(breakdown, *v)
		}

		// Sort by year desc
		sort.Slice(breakdown, func(i, j int) bool {
			return breakdown[i].Tahun > breakdown[j].Tahun
		})

		return &dto.ReportResponse{
			TotalIncome:  totalIncome,
			TotalExpense: totalExpense,
			NetSavings:   totalIncome - totalExpense,
			Breakdown:    breakdown,
		}, nil

	case "daily":
		// Last 30 days
		now := time.Now()
		start := now.AddDate(0, 0, -29)
		incSumList, err := s.incomeRepo.GetDailySum(userID, start, now)
		if err != nil {
			return nil, err
		}
		expSumList, err := s.expenseRepo.GetDailySum(userID, start, now)
		if err != nil {
			return nil, err
		}

		type DailyReportItem struct {
			Tanggal string  `json:"tanggal"`
			Income  float64 `json:"income"`
			Expense float64 `json:"expense"`
		}

		incMap := make(map[string]float64)
		for _, v := range incSumList {
			incMap[v.Date.Format("2006-01-02")] = v.Total
			totalIncome += v.Total
		}
		expMap := make(map[string]float64)
		for _, v := range expSumList {
			expMap[v.Date.Format("2006-01-02")] = v.Total
			totalExpense += v.Total
		}

		breakdown := make([]DailyReportItem, 30)
		for i := 0; i < 30; i++ {
			d := start.AddDate(0, 0, i)
			dateStr := d.Format("2006-01-02")
			breakdown[i] = DailyReportItem{
				Tanggal: dateStr,
				Income:  incMap[dateStr],
				Expense: expMap[dateStr],
			}
		}

		return &dto.ReportResponse{
			TotalIncome:  totalIncome,
			TotalExpense: totalExpense,
			NetSavings:   totalIncome - totalExpense,
			Breakdown:    breakdown,
		}, nil

	default: // "weekly" (last 8 weeks)
		now := time.Now()
		start := now.AddDate(0, 0, -56) // ~8 weeks ago
		incSumList, err := s.incomeRepo.GetWeeklySum(userID, start, now)
		if err != nil {
			return nil, err
		}
		expSumList, err := s.expenseRepo.GetWeeklySum(userID, start, now)
		if err != nil {
			return nil, err
		}

		incMap := make(map[int]float64)
		for _, v := range incSumList {
			incMap[v.WeekNum] = v.Total
			totalIncome += v.Total
		}
		expMap := make(map[int]float64)
		for _, v := range expSumList {
			expMap[v.WeekNum] = v.Total
			totalExpense += v.Total
		}

		breakdown := []dto.WeeklyReportItem{}
		for i := 0; i < 8; i++ {
			d := start.AddDate(0, 0, i*7)
			_, week := d.ISOWeek()
			breakdown = append(breakdown, dto.WeeklyReportItem{
				Minggu:  "Minggu " + d.Format("02 Jan"),
				Income:  incMap[week],
				Expense: expMap[week],
			})
		}

		return &dto.ReportResponse{
			TotalIncome:  totalIncome,
			TotalExpense: totalExpense,
			NetSavings:   totalIncome - totalExpense,
			Breakdown:    breakdown,
		}, nil
	}

	return nil, errors.New("invalid report type")
}
