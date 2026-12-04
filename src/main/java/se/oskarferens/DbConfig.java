package se.oskarferens;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

// reads the login from environment variables, so no password is in the code
public final class DbConfig {

    private DbConfig() {
    }

    public static String url() {
        return require("DB_URL");
    }

    public static String user() {
        return require("DB_USER");
    }

    public static String password() {
        return require("DB_PASSWORD");
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url(), user(), password());
    }

    private static String require(String key) {
        String value = System.getenv(key);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Environment variable " + key + " is not set");
        }
        return value;
    }
}