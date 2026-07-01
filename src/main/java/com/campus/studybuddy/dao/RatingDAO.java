package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.Rating;
import com.campus.studybuddy.model.User;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 评价DAO
 */
public class RatingDAO {

    /**
     * 插入评价
     */
    public int insert(Rating rating) {
        String sql = "INSERT INTO rating (rater_id, rated_id, match_id, score, content) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, rating.getRaterId());
            ps.setInt(2, rating.getRatedId());
            ps.setInt(3, rating.getMatchId());
            ps.setInt(4, rating.getScore());
            ps.setString(5, rating.getContent());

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

    /**
     * 根据ID查找评价
     */
    public Rating findById(int ratingId) {
        String sql = "SELECT * FROM rating WHERE rating_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, ratingId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractRating(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * 查找我给出的评价
     */
    public List<Rating> findByRaterId(int raterId) {
        String sql = "SELECT * FROM rating WHERE rater_id = ? ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Rating> ratings = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, raterId);
            rs = ps.executeQuery();

            while (rs.next()) {
                ratings.add(extractRating(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return ratings;
    }

    /**
     * 查找我收到的评价
     */
    public List<Rating> findByRatedId(int ratedId) {
        String sql = "SELECT * FROM rating WHERE rated_id = ? ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Rating> ratings = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, ratedId);
            rs = ps.executeQuery();

            while (rs.next()) {
                ratings.add(extractRating(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return ratings;
    }

    /**
     * 计算用户平均评分
     */
    public double getAverageRating(int userId) {
        String sql = "SELECT AVG(score) as avg_score FROM rating WHERE rated_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (rs.next()) {
                double avgScore = rs.getDouble("avg_score");
                return rs.wasNull() ? 5.0 : avgScore;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return 5.0;
    }

    /**
     * 检查是否已存在评价（高效单条查询）
     */
    public boolean existsByRaterAndRatedAndMatch(int raterId, int ratedId, int matchId) {
        String sql = "SELECT COUNT(*) FROM rating WHERE rater_id = ? AND rated_id = ? AND match_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, raterId);
            ps.setInt(2, ratedId);
            ps.setInt(3, matchId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return false;
    }

    /**
     * 查找收到的评价（关联评价者信息）
     */
    public List<Rating> findByRatedIdWithRater(int ratedId) {
        String sql = "SELECT r.*, u.name AS rater_name, u.department AS rater_dept, u.grade AS rater_grade "
                   + "FROM rating r LEFT JOIN user u ON r.rater_id = u.user_id "
                   + "WHERE r.rated_id = ? ORDER BY r.create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Rating> ratings = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, ratedId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Rating rating = extractRating(rs);
                User rater = new User();
                rater.setUserId(rating.getRaterId());
                rater.setName(rs.getString("rater_name"));
                rater.setDepartment(rs.getString("rater_dept"));
                rater.setGrade(rs.getString("rater_grade"));
                rating.setRater(rater);
                ratings.add(rating);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return ratings;
    }

    /**
     * 查找给出的评价（关联被评价者信息）
     */
    public List<Rating> findByRaterIdWithRated(int raterId) {
        String sql = "SELECT r.*, u.name AS rated_name, u.department AS rated_dept, u.grade AS rated_grade "
                   + "FROM rating r LEFT JOIN user u ON r.rated_id = u.user_id "
                   + "WHERE r.rater_id = ? ORDER BY r.create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Rating> ratings = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, raterId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Rating rating = extractRating(rs);
                User rated = new User();
                rated.setUserId(rating.getRatedId());
                rated.setName(rs.getString("rated_name"));
                rated.setDepartment(rs.getString("rated_dept"));
                rated.setGrade(rs.getString("rated_grade"));
                rating.setRated(rated);
                ratings.add(rating);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return ratings;
    }

    /**
     * 提取评价对象
     */
    private Rating extractRating(ResultSet rs) throws SQLException {
        Rating rating = new Rating();
        rating.setRatingId(rs.getInt("rating_id"));
        rating.setRaterId(rs.getInt("rater_id"));
        rating.setRatedId(rs.getInt("rated_id"));
        rating.setMatchId(rs.getInt("match_id"));
        rating.setScore(rs.getInt("score"));
        rating.setContent(rs.getString("content"));
        rating.setCreateTime(rs.getTimestamp("create_time"));
        return rating;
    }
}
