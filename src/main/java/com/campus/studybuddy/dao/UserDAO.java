package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public int insert(User user) {
        String sql = "INSERT INTO user (username, password, name, gender, department, grade, phone, subject_tags, study_preference) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getName());
            ps.setString(4, user.getGender());
            ps.setString(5, user.getDepartment());
            ps.setString(6, user.getGrade());
            ps.setString(7, user.getPhone());
            ps.setString(8, user.getSubjectTags());
            ps.setString(9, user.getStudyPreference());

            int result = ps.executeUpdate();
            if (result > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return 0;
    }

    public User findByUsername(String username) {
        String sql = "SELECT * FROM user WHERE username = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    public User findById(int userId) {
        String sql = "SELECT * FROM user WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    public List<User> findCandidates(int excludeUserId) {
        String sql = "SELECT * FROM user WHERE user_id != ? LIMIT 100";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<User> users = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, excludeUserId);
            rs = ps.executeQuery();

            while (rs.next()) {
                users.add(extractUser(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return users;
    }

    public boolean update(User user) {
        String sql = "UPDATE user SET name=?, gender=?, department=?, grade=?, phone=?, subject_tags=?, study_preference=? WHERE user_id=?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, user.getName());
            ps.setString(2, user.getGender());
            ps.setString(3, user.getDepartment());
            ps.setString(4, user.getGrade());
            ps.setString(5, user.getPhone());
            ps.setString(6, user.getSubjectTags());
            ps.setString(7, user.getStudyPreference());
            ps.setInt(8, user.getUserId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    public boolean updateAIConfig(User user) {
        String sql = "UPDATE user SET ai_api_type=?, ai_api_key=?, ai_api_endpoint=? WHERE user_id=?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, user.getAiApiType());
            ps.setString(2, user.getAiApiKey());
            ps.setString(3, user.getAiApiEndpoint());
            ps.setInt(4, user.getUserId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    private User extractUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getInt("user_id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setName(rs.getString("name"));
        user.setGender(rs.getString("gender"));
        user.setDepartment(rs.getString("department"));
        user.setGrade(rs.getString("grade"));
        user.setPhone(rs.getString("phone"));
        user.setSubjectTags(rs.getString("subject_tags"));
        user.setStudyPreference(rs.getString("study_preference"));
        user.setReputation(rs.getDouble("reputation"));
        user.setCreateTime(rs.getTimestamp("create_time"));
        // AI相关字段
        user.setAiApiType(rs.getString("ai_api_type"));
        user.setAiApiKey(rs.getString("ai_api_key"));
        user.setAiApiEndpoint(rs.getString("ai_api_endpoint"));
        return user;
    }
}
