package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.StudyGroup;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class StudyGroupDAO {

    public int insert(StudyGroup group) {
        String sql = "INSERT INTO study_group (name, creator_id, description, max_members) VALUES (?, ?, ?, ?)";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setString(1, group.getName());
            ps.setInt(2, group.getCreatorId());
            ps.setString(3, group.getDescription());
            ps.setInt(4, group.getMaxMembers());
            if (ps.executeUpdate() > 0) { rs = ps.getGeneratedKeys(); if (rs.next()) return rs.getInt(1); }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return 0;
    }

    public StudyGroup findById(int groupId) {
        String sql = "SELECT * FROM study_group WHERE group_id = ?";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); ps.setInt(1, groupId);
            rs = ps.executeQuery(); if (rs.next()) return extract(rs);
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return null;
    }

    public List<StudyGroup> findAll() {
        String sql = "SELECT * FROM study_group ORDER BY create_time DESC";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        List<StudyGroup> list = new ArrayList<>();
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); rs = ps.executeQuery();
            while (rs.next()) list.add(extract(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return list;
    }

    public List<StudyGroup> findByUserId(int userId) {
        String sql = "SELECT g.* FROM study_group g JOIN group_member gm ON g.group_id = gm.group_id WHERE gm.user_id = ? ORDER BY g.create_time DESC";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        List<StudyGroup> list = new ArrayList<>();
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); ps.setInt(1, userId);
            rs = ps.executeQuery(); while (rs.next()) list.add(extract(rs));
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return list;
    }

    public boolean delete(int groupId) {
        String sql = "DELETE FROM study_group WHERE group_id = ?";
        Connection conn = null; PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); ps.setInt(1, groupId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps); }
        return false;
    }

    public int getMemberCount(int groupId) {
        String sql = "SELECT COUNT(*) FROM group_member WHERE group_id = ?";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); ps.setInt(1, groupId);
            rs = ps.executeQuery(); if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return 0;
    }

    /** 加入小组 */
    public boolean join(int groupId, int userId) {
        String sql = "INSERT INTO group_member (group_id, user_id, role) VALUES (?, ?, 'member')";
        Connection conn = null; PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql);
            ps.setInt(1, groupId); ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps); }
        return false;
    }

    /** 创建者自动加入 */
    public boolean joinAsCreator(int groupId, int userId) {
        String sql = "INSERT INTO group_member (group_id, user_id, role) VALUES (?, ?, 'creator')";
        Connection conn = null; PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql);
            ps.setInt(1, groupId); ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps); }
        return false;
    }

    /** 退出小组 */
    public boolean leave(int groupId, int userId) {
        String sql = "DELETE FROM group_member WHERE group_id = ? AND user_id = ?";
        Connection conn = null; PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql);
            ps.setInt(1, groupId); ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps); }
        return false;
    }

    /** 检查是否已是成员 */
    public boolean isMember(int groupId, int userId) {
        String sql = "SELECT COUNT(*) FROM group_member WHERE group_id = ? AND user_id = ?";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql);
            ps.setInt(1, groupId); ps.setInt(2, userId);
            rs = ps.executeQuery(); if (rs.next()) return rs.getInt(1) > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return false;
    }

    /** 获取小组成员列表 */
    public List<Integer> getMemberIds(int groupId) {
        String sql = "SELECT user_id FROM group_member WHERE group_id = ?";
        Connection conn = null; PreparedStatement ps = null; ResultSet rs = null;
        List<Integer> ids = new ArrayList<>();
        try {
            conn = DBUtil.getConnection(); ps = conn.prepareStatement(sql); ps.setInt(1, groupId);
            rs = ps.executeQuery(); while (rs.next()) ids.add(rs.getInt("user_id"));
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBUtil.close(conn, ps, rs); }
        return ids;
    }

    private StudyGroup extract(ResultSet rs) throws SQLException {
        StudyGroup g = new StudyGroup();
        g.setGroupId(rs.getInt("group_id"));
        g.setName(rs.getString("name"));
        g.setCreatorId(rs.getInt("creator_id"));
        g.setDescription(rs.getString("description"));
        g.setMaxMembers(rs.getInt("max_members"));
        g.setCreateTime(rs.getTimestamp("create_time"));
        return g;
    }
}
