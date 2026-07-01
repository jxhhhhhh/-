package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.MatchRequest;
import com.campus.studybuddy.model.User;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 匹配请求DAO
 */
public class MatchRequestDAO {

    /**
     * 插入匹配请求
     */
    public int insert(MatchRequest request) {
        String sql = "INSERT INTO match_request (sender_id, receiver_id, demand_id, message, status) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, request.getSenderId());
            ps.setInt(2, request.getReceiverId());
            ps.setInt(3, request.getDemandId());
            ps.setString(4, request.getMessage());
            ps.setString(5, request.getStatus());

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
     * 根据ID查找匹配请求
     */
    public MatchRequest findById(int requestId) {
        String sql = "SELECT * FROM match_request WHERE request_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, requestId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractRequest(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * 查找我发送的请求
     */
    public List<MatchRequest> findSentByUserId(int userId) {
        String sql = "SELECT * FROM match_request WHERE sender_id = ? ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<MatchRequest> requests = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                requests.add(extractRequest(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return requests;
    }

    /**
     * 查找我收到的请求
     */
    public List<MatchRequest> findReceivedByUserId(int userId) {
        String sql = "SELECT * FROM match_request WHERE receiver_id = ? ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<MatchRequest> requests = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                requests.add(extractRequest(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return requests;
    }

    /**
     * 更新请求状态
     */
    public boolean updateStatus(int requestId, String status) {
        String sql = "UPDATE match_request SET status = ? WHERE request_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, requestId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    /**
     * 提取匹配请求对象
     */
    private MatchRequest extractRequest(ResultSet rs) throws SQLException {
        MatchRequest request = new MatchRequest();
        request.setRequestId(rs.getInt("request_id"));
        request.setSenderId(rs.getInt("sender_id"));
        request.setReceiverId(rs.getInt("receiver_id"));
        request.setDemandId(rs.getInt("demand_id"));
        request.setMessage(rs.getString("message"));
        request.setStatus(rs.getString("status"));
        request.setCreateTime(rs.getTimestamp("create_time"));
        return request;
    }
}
