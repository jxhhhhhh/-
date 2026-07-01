package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.ChatMessage;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class ChatDAO {

    public int insert(ChatMessage message) {
        String sql = "INSERT INTO chat_message (sender_id, receiver_id, content, message_type) VALUES (?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, message.getSenderId());
            ps.setInt(2, message.getReceiverId());
            ps.setString(3, message.getContent());
            ps.setString(4, message.getMessageType() != null ? message.getMessageType() : "text");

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

    public List<ChatMessage> findByUsers(int userId1, int userId2) {
        return findByUsers(userId1, userId2, 200);
    }

    public List<ChatMessage> findByUsers(int userId1, int userId2, int limit) {
        String sql = "SELECT * FROM chat_message WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?) ORDER BY send_time DESC LIMIT ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<ChatMessage> messages = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId1);
            ps.setInt(2, userId2);
            ps.setInt(3, userId2);
            ps.setInt(4, userId1);
            ps.setInt(5, limit);
            rs = ps.executeQuery();

            while (rs.next()) {
                messages.add(extractMessage(rs));
            }
            // DESC 查询后反转，保持时间正序
            Collections.reverse(messages);
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return messages;
    }

    public List<ChatMessage> findUnreadByReceiver(int receiverId) {
        String sql = "SELECT * FROM chat_message WHERE receiver_id = ? AND is_read = FALSE ORDER BY send_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<ChatMessage> messages = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, receiverId);
            rs = ps.executeQuery();

            while (rs.next()) {
                messages.add(extractMessage(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return messages;
    }

    public List<Integer> findPartnerIds(int userId) {
        String sql = "SELECT DISTINCT CASE WHEN sender_id = ? THEN receiver_id ELSE sender_id END AS partner_id " +
                     "FROM chat_message WHERE sender_id = ? OR receiver_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Integer> ids = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, userId);
            ps.setInt(3, userId);
            rs = ps.executeQuery();

            while (rs.next()) {
                ids.add(rs.getInt("partner_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return ids;
    }

    public boolean markAsRead(int messageId) {
        String sql = "UPDATE chat_message SET is_read = TRUE WHERE message_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, messageId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    /**
     * 批量标记某用户发给我的所有未读消息为已读
     */
    public int markAsReadByPair(int receiverId, int senderId) {
        String sql = "UPDATE chat_message SET is_read = TRUE WHERE receiver_id = ? AND sender_id = ? AND is_read = FALSE";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, receiverId);
            ps.setInt(2, senderId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return 0;
    }

    /**
     * 获取指定用户发给我的未读消息数量
     */
    public int getUnreadCount(int receiverId, int senderId) {
        String sql = "SELECT COUNT(*) FROM chat_message WHERE receiver_id = ? AND sender_id = ? AND is_read = FALSE";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, receiverId);
            ps.setInt(2, senderId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return 0;
    }

    /**
     * 获取两个用户之间的最后一条消息
     */
    public ChatMessage getLastMessage(int userId1, int userId2) {
        String sql = "SELECT * FROM chat_message WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?) ORDER BY send_time DESC LIMIT 1";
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
                return extractMessage(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    private ChatMessage extractMessage(ResultSet rs) throws SQLException {
        ChatMessage message = new ChatMessage();
        message.setMessageId(rs.getInt("message_id"));
        message.setSenderId(rs.getInt("sender_id"));
        message.setReceiverId(rs.getInt("receiver_id"));
        message.setContent(rs.getString("content"));
        message.setSendTime(rs.getTimestamp("send_time"));
        message.setRead(rs.getBoolean("is_read"));
        try {
            message.setMessageType(rs.getString("message_type"));
        } catch (SQLException e) {
            message.setMessageType("text");
        }
        return message;
    }
}
