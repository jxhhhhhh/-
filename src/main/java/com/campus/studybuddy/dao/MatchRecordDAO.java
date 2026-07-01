package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.MatchRecord;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 匹配记录DAO
 */
public class MatchRecordDAO {

    /**
     * 插入匹配记录
     */
    public int insert(MatchRecord record) {
        String sql = "INSERT INTO match_record (user_a_id, user_b_id, demand_id, status, match_score) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, record.getUserAId());
            ps.setInt(2, record.getUserBId());
            ps.setInt(3, record.getDemandId());
            ps.setString(4, record.getStatus());
            ps.setDouble(5, record.getMatchScore());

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
     * 查找两个用户之间的活跃匹配记录
     */
    public MatchRecord findActiveByUsers(int userId1, int userId2) {
        String sql = "SELECT * FROM match_record WHERE status = 'active' AND " +
                     "((user_a_id = ? AND user_b_id = ?) OR (user_a_id = ? AND user_b_id = ?))";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId1);
            ps.setInt(2, userId2);
            ps.setInt(3, userId2);
            ps.setInt(4, userId1);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractRecord(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * 查找用户所有匹配记录
     */
    public List<MatchRecord> findByUserId(int userId) {
        String sql = "SELECT * FROM match_record WHERE user_a_id = ? OR user_b_id = ? ORDER BY match_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<MatchRecord> records = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                records.add(extractRecord(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return records;
    }

    private MatchRecord extractRecord(ResultSet rs) throws SQLException {
        MatchRecord record = new MatchRecord();
        record.setMatchId(rs.getInt("match_id"));
        record.setUserAId(rs.getInt("user_a_id"));
        record.setUserBId(rs.getInt("user_b_id"));
        // demand_id 可能为 NULL（ON DELETE SET NULL），用 getInt 前先判断
        int demandId = rs.getInt("demand_id");
        record.setDemandId(rs.wasNull() ? 0 : demandId);
        record.setMatchTime(rs.getTimestamp("match_time"));
        record.setEndTime(rs.getTimestamp("end_time"));
        record.setStatus(rs.getString("status"));
        try {
            record.setMatchScore(rs.getDouble("match_score"));
        } catch (SQLException e) {
            // match_score 字段可能不存在（旧数据库兼容）
            record.setMatchScore(0);
        }
        return record;
    }
}
