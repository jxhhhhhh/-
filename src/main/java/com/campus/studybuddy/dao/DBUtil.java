package com.campus.studybuddy.dao;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Properties;

/**
 * 数据库工具类 — 使用 HikariCP 连接池
 * 每次 getConnection() 从池中借用连接，close() 归还而非销毁
 */
public class DBUtil {
    private static final HikariDataSource dataSource;

    static {
        Properties props = new Properties();
        try (InputStream is = DBUtil.class.getClassLoader().getResourceAsStream("jdbc.properties")) {
            if (is != null) {
                props.load(is);
            } else {
                props.setProperty("url", "jdbc:mysql://localhost:3306/studybuddy?useSSL=false&serverTimezone=UTC&characterEncoding=utf8");
                props.setProperty("username", "root");
                props.setProperty("password", "123456");
                props.setProperty("driver", "com.mysql.cj.jdbc.Driver");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(props.getProperty("url"));
        config.setUsername(props.getProperty("username"));
        config.setPassword(props.getProperty("password"));
        config.setDriverClassName(props.getProperty("driver", "com.mysql.cj.jdbc.Driver"));

        // 连接池配置
        config.setMaximumPoolSize(10);          // 最大连接数
        config.setMinimumIdle(2);               // 最小空闲连接
        config.setConnectionTimeout(30000);     // 获取连接超时 30s
        config.setIdleTimeout(600000);          // 空闲连接存活 10 分钟
        config.setMaxLifetime(1800000);         // 连接最大存活 30 分钟

        dataSource = new HikariDataSource(config);
    }

    public static Connection getConnection() throws SQLException {
        return dataSource.getConnection();
    }

    public static void close(Connection conn, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close(); // 归还到连接池
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public static void close(Connection conn, PreparedStatement ps) {
        close(conn, ps, null);
    }
}
