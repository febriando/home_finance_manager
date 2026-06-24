package middleware

import (
	"net/http"
	"strings"

	"backend/internal/helper"
	"backend/pkg/jwt"

	"github.com/gin-gonic/gin"
)

func AuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			helper.ErrorResponse(c, http.StatusUnauthorized, "Missing Authorization Header", nil)
			c.Abort()
			return
		}

		parts := strings.Split(authHeader, " ")
		if len(parts) != 2 || parts[0] != "Bearer" {
			helper.ErrorResponse(c, http.StatusUnauthorized, "Invalid Authorization Header Format", nil)
			c.Abort()
			return
		}

		tokenStr := parts[1]
		claims, err := jwt.ValidateAccessToken(tokenStr)
		if err != nil {
			helper.ErrorResponse(c, http.StatusUnauthorized, "Invalid or Expired Access Token", []string{err.Error()})
			c.Abort()
			return
		}

		// Set variables to context
		c.Set("userID", claims.UserID)
		c.Set("role", claims.Role)

		c.Next()
	}
}

func RoleMiddleware(requiredRole string) gin.HandlerFunc {
	return func(c *gin.Context) {
		role, exists := c.Get("role")
		if !exists || role.(string) != requiredRole {
			helper.ErrorResponse(c, http.StatusForbidden, "Forbidden Access", nil)
			c.Abort()
			return
		}
		c.Next()
	}
}
