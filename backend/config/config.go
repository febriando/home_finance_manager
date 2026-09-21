package config

import (
	"log"
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	Port                     string
	AppUrl                   string
	DBHost                   string
	DBPort                   string
	DBUser                   string
	DBPassword               string
	DBName                   string
	JWTSecret                string
	JWTRefreshSecret         string
	JWTExpirationMinutes     int
	JWTRefreshExpirationDays int
}

var AppConfig *Config

func LoadConfig() {
	// Try loading from .env file, ignore error if it doesn't exist (e.g. in production Docker environments)
	_ = godotenv.Load()

	jwtExp, err := strconv.Atoi(getEnv("JWT_EXPIRATION_MINUTES", "60"))
	if err != nil {
		jwtExp = 60
	}

	jwtRefExp, err := strconv.Atoi(getEnv("JWT_REFRESH_EXPIRATION_DAYS", "7"))
	if err != nil {
		jwtRefExp = 7
	}

	AppConfig = &Config{
		Port:                     getEnv("PORT", "8080"),
		AppUrl:                   getEnv("APP_URL", "http://localhost:8080"),
		DBHost:                   getEnv("DB_HOST", "localhost"),
		DBPort:                   getEnv("DB_PORT", "3306"),
		DBUser:                   getEnv("DB_USER", "family_kas_user"),
		DBPassword:               getEnv("DB_PASSWORD", "family_kas_password"),
		DBName:                   getEnv("DB_NAME", "family_kas"),
		JWTSecret:                getEnv("JWT_SECRET", "defaultjwtsecretkey"),
		JWTRefreshSecret:         getEnv("JWT_REFRESH_SECRET", "defaultrefreshsecretkey"),
		JWTExpirationMinutes:     jwtExp,
		JWTRefreshExpirationDays: jwtRefExp,
	}

	log.Printf("Configuration loaded successfully. Server starting on port %s", AppConfig.Port)
}

func getEnv(key, fallback string) string {
	if value, exists := os.LookupEnv(key); exists {
		return value
	}
	return fallback
}
