package dto

import "time"

type ChartDataPoint struct {
	Label string  `json:"label"`
	Value float64 `json:"value"`
}

type ExpenseCategoryStat struct {
	CategoryID uint    `json:"category_id"`
	Name       string  `json:"name"`
	Nominal    float64 `json:"nominal"`
	Percentage float64 `json:"percentage"`
	Color      string  `json:"color"`
}

type RecentTransaction struct {
	ID          uint      `json:"id"`
	Type        string    `json:"type"` // "income" or "expense"
	Category    string    `json:"category"`
	CategoryIcon string   `json:"category_icon"`
	CategoryColor string  `json:"category_color"`
	Nominal     float64   `json:"nominal"`
	Tanggal     time.Time `json:"tanggal"`
	Catatan     string    `json:"catatan"`
}

type DashboardResponse struct {
	TotalSaldo           float64                `json:"total_saldo"`
	TotalPemasukan       float64                `json:"total_pemasukan"`
	TotalPengeluaran     float64                `json:"total_pengeluaran"`
	BudgetBulan          float64                `json:"budget_bulan"`
	SisaBudget           float64                `json:"sisa_budget"`
	GrafikBulanan        []ChartDataPoint       `json:"grafik_bulanan"`
	GrafikHarian         []ChartDataPoint       `json:"grafik_harian"`
	StatistikPengeluaran []ExpenseCategoryStat  `json:"statistik_pengeluaran"`
	RingkasanTransaksi   []RecentTransaction    `json:"ringkasan_transaksi"`
}

type MonthlyReportItem struct {
	Bulan   string  `json:"bulan"` // e.g., "Januari", "Februari"
	Income  float64 `json:"income"`
	Expense float64 `json:"expense"`
}

type WeeklyReportItem struct {
	Minggu  string  `json:"minggu"` // e.g., "Minggu 1", "Minggu 2"
	Income  float64 `json:"income"`
	Expense float64 `json:"expense"`
}

type ReportResponse struct {
	TotalIncome  float64             `json:"total_income"`
	TotalExpense float64             `json:"total_expense"`
	NetSavings   float64             `json:"net_savings"`
	Breakdown    interface{}         `json:"breakdown"` // daily, weekly, monthly, or yearly breakdown array
}
