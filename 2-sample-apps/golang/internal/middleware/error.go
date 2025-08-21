package middleware

import (
	"github.com/gofiber/fiber/v2"
	"github.com/sirupsen/logrus"
)

func ErrorHandler(log *logrus.Logger) fiber.ErrorHandler {
	return func(c *fiber.Ctx, err error) error {
		requestID := getRequestID(c)

		log.WithFields(logrus.Fields{
			"request_id": requestID,
			"error":      err.Error(),
		}).Error("Unhandled error")

		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{
			"error":      "Internal server error",
			"request_id": requestID,
		})
	}
}
