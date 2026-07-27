package com.cleaningService.util;

import io.github.cdimascio.dotenv.Dotenv;

public final class Config {

    private static final Dotenv dotenv =
            Dotenv.configure()
                  .ignoreIfMissing()
                  .load();

    private Config() {}

    public static final String DB_URL =
            getRequiredValue("DB_URL");

    public static final String DB_USER =
            getRequiredValue("DB_USER");

    public static final String DB_PASSWORD =
            getRequiredValue("DB_PASSWORD");

    public static final String STRIPE_SECRET_KEY =
            getRequiredValue("STRIPE_SECRET_KEY");

    public static final String STRIPE_PUBLISHABLE_KEY =
            getRequiredValue("STRIPE_PUBLISHABLE_KEY");

    public static final String MAIL_USERNAME =
            getRequiredValue("MAIL_USERNAME");

    public static final String MAIL_APP_PASSWORD =
            getRequiredValue("MAIL_APP_PASSWORD");

    public static final String MAIL_FROM_NAME =
            getOptionalValue(
                    "MAIL_FROM_NAME",
                    "Shiny Home Services");

    private static String getRequiredValue(
            String key) {

        String value =
                dotenv.get(key);

        if (value == null
                || value.trim().isEmpty()) {

            value =
                    System.getenv(key);
        }

        if (value == null
                || value.trim().isEmpty()) {

            value =
                    System.getProperty(key);
        }

        if (value == null
                || value.trim().isEmpty()) {

            throw new IllegalStateException(
                    key + " is missing.");
        }

        return value.trim();
    }

    private static String getOptionalValue(
            String key,
            String defaultValue) {

        String value =
                dotenv.get(key);

        if (value == null
                || value.trim().isEmpty()) {

            value =
                    System.getenv(key);
        }

        if (value == null
                || value.trim().isEmpty()) {

            value =
                    System.getProperty(key);
        }

        return value == null
                ? defaultValue
                : value.trim();
    }
}