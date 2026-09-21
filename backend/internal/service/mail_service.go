package service

import (
	"crypto/tls"
	"errors"
	"fmt"
	"log"
	"net"
	"net/smtp"
	"time"

	"backend/config"
	"backend/database"
	"backend/internal/entity"
)

type MailService interface {
	SendVerificationEmail(toEmail, toName, token string) error
}

type mailService struct{}

func NewMailService() MailService {
	return &mailService{}
}

func (s *mailService) SendVerificationEmail(toEmail, toName, token string) error {
	// 1. Fetch SMTP settings from DB
	var settings entity.SmtpSetting
	err := database.DB.First(&settings).Error
	if err != nil {
		log.Printf("SMTP settings not configured in database: %v", err)
		return errors.New("layanan email belum dikonfigurasi oleh administrator")
	}

	if settings.Host == "" || settings.Port == 0 || settings.Username == "" {
		return errors.New("layanan email belum dikonfigurasi lengkap")
	}

	// 2. Prepare verification link
	verifyUrl := fmt.Sprintf("%s/api/v1/auth/verify-email?token=%s", config.AppConfig.AppUrl, token)

	// 3. Compose email headers & body
	subject := "Subject: Verifikasi Akun FamilyKas\r\n"
	mime := "MIME-version: 1.0;\r\nContent-Type: text/html; charset=\"UTF-8\";\r\n\r\n"
	
	body := fmt.Sprintf(`<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Verifikasi Akun FamilyKas</title>
</head>
<body style="font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; line-height: 1.6; color: #333; max-width: 600px; margin: 0 auto; padding: 20px; background-color: #f8f9fa;">
    <div style="background-color: #0f2c59; color: #ffffff; padding: 25px; text-align: center; border-radius: 6px 6px 0 0;">
        <h1 style="margin: 0; font-size: 26px; font-weight: bold; letter-spacing: 1px;">FamilyKas</h1>
    </div>
    <div style="padding: 30px; background-color: #ffffff; border: 1px solid #e2e8f0; border-top: none; border-radius: 0 0 6px 6px;">
        <p style="font-size: 16px;">Halo <strong>%s</strong>,</p>
        <p>Terima kasih telah bergabung dengan <strong>FamilyKas</strong>. Silakan klik tombol di bawah ini untuk memverifikasi alamat email Anda dan mengaktifkan fitur sinkronisasi cloud:</p>
        <div style="text-align: center; margin: 35px 0;">
            <a href="%s" style="background-color: #0f2c59; color: #ffffff; padding: 14px 28px; text-decoration: none; border-radius: 4px; font-weight: bold; display: inline-block;">Verifikasi Email Saya</a>
        </div>
        <p>Jika tombol di atas tidak bekerja, silakan salin dan tempel tautan berikut ke browser Anda:</p>
        <p style="word-break: break-all; font-size: 13px;"><a href="%s" style="color: #4f709c; text-decoration: none;">%s</a></p>
        <p style="font-size: 14px; color: #718096; margin-top: 25px;">Tautan verifikasi ini hanya berlaku selama 24 jam.</p>
        <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 25px 0;">
        <p style="font-size: 11px; color: #a0aec0; text-align: center; margin: 0;">Ini adalah email otomatis dari sistem FamilyKas. Mohon tidak membalas email ini.</p>
    </div>
</body>
</html>`, toName, verifyUrl, verifyUrl, verifyUrl)

	messageId := fmt.Sprintf("Message-ID: <%d.%s@familykas.local>\r\n", time.Now().UnixNano(), token)
	msg := []byte(fmt.Sprintf("To: %s\r\nFrom: %s <%s>\r\n%s%s%s%s", 
		toEmail, settings.SenderName, settings.SenderEmail, messageId, subject, mime, body))

	// 4. Send Email using Net/SMTP
	err = sendEmailRobust(settings.Host, settings.Port, settings.Username, settings.Password, settings.SenderEmail, toEmail, msg)
	if err != nil {
		log.Printf("SMTP send failed: %v", err)
		return fmt.Errorf("gagal mengirim email: %w", err)
	}

	return nil
}

func sendEmailRobust(host string, port int, username, password, from, to string, msg []byte) error {
	addr := fmt.Sprintf("%s:%d", host, port)
	
	var auth smtp.Auth
	if username != "" {
		auth = smtp.PlainAuth("", username, password, host)
	}

	if port == 465 {
		// SSL/TLS connection
		tlsconfig := &tls.Config{
			InsecureSkipVerify: true,
			ServerName:         host,
		}

		conn, err := tls.Dial("tcp", addr, tlsconfig)
		if err != nil {
			return err
		}
		defer conn.Close()

		c, err := smtp.NewClient(conn, host)
		if err != nil {
			return err
		}
		defer c.Close()

		if auth != nil {
			if err = c.Auth(auth); err != nil {
				return err
			}
		}

		if err = c.Mail(from); err != nil {
			return err
		}

		if err = c.Rcpt(to); err != nil {
			return err
		}

		w, err := c.Data()
		if err != nil {
			return err
		}

		_, err = w.Write(msg)
		if err != nil {
			return err
		}

		err = w.Close()
		if err != nil {
			return err
		}

		return c.Quit()
	} else {
		// Standard STARTTLS connection
		conn, err := net.Dial("tcp", addr)
		if err != nil {
			return err
		}
		defer conn.Close()

		c, err := smtp.NewClient(conn, host)
		if err != nil {
			return err
		}
		defer c.Close()

		tlsconfig := &tls.Config{
			InsecureSkipVerify: true,
			ServerName:         host,
		}
		if err = c.StartTLS(tlsconfig); err != nil {
			return err
		}

		if auth != nil {
			if err = c.Auth(auth); err != nil {
				return err
			}
		}

		if err = c.Mail(from); err != nil {
			return err
		}
		if err = c.Rcpt(to); err != nil {
			return err
		}
		w, err := c.Data()
		if err != nil {
			return err
		}
		_, err = w.Write(msg)
		if err != nil {
			return err
		}
		err = w.Close()
		if err != nil {
			return err
		}
		return c.Quit()
	}
}
