package com.campus.studybuddy.dao;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Properties;

public class DBUtil {
    private static String url;
    private static String username;
    private static String password;
    private static String driver;

    static {
        Properties props = new Properties();
        InputStream is = DBUtil.class.getClassLoader().getResourceAsStream("jdbc.properties");
        try {
            if (is != null) {
                props.load(is);
            } else {
                props.setProperty("url", "jdbc:mysql://localhost:3306/studybuddy?useSSL=false&serverTimezone=UTC&characterEncoding=utf8");
                props.setProperty("username", "root");
                props.setProperty("password", "root");
                props.setProperty("driver", "com.mysql.cj.jdbc.Driver");
            }
            url = props.getProperty("url");
            username = props.getProperty("username");
            password = props.getProperty("password");
            driver = props.getProperty("driver");
            Class.forName(driver);
        } catch (IOException | ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }

    public static void close(Connection conn, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public static void close(Connection conn, PreparedStatement ps) {
        close(conn, ps, null);
    }
}
