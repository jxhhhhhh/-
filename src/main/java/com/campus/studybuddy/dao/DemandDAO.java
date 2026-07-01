package com.campus.studybuddy.dao;

import com.campus.studybuddy.model.StudyDemand;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class DemandDAO {

    public int insert(StudyDemand demand) {
        String sql = "INSERT INTO study_demand (user_id, category, subject_tag, goal, schedule, location_pref, study_method, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setInt(1, demand.getUserId());
            ps.setString(2, demand.getCategory());
            ps.setString(3, demand.getSubjectTag());
            ps.setString(4, demand.getGoal());
            ps.setString(5, demand.getSchedule());
            ps.setString(6, demand.getLocationPref());
            ps.setString(7, demand.getStudyMethod());
            ps.setString(8, demand.getStatus());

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

    public StudyDemand findById(int demandId) {
        String sql = "SELECT * FROM study_demand WHERE demand_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, demandId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractDemand(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    public StudyDemand findLatestByUserId(int userId) {
        String sql = "SELECT * FROM study_demand WHERE user_id = ? AND status = 'pending' ORDER BY create_time DESC LIMIT 1";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (rs.next()) {
                return extractDemand(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return null;
    }

    public List<StudyDemand> findAll() {
        return findByCategory(null);
    }

    public List<StudyDemand> findByCategory(String category) {
        String sql = (category != null && !category.isEmpty())
            ? "SELECT * FROM study_demand WHERE status = 'pending' AND category = ? ORDER BY create_time DESC"
            : "SELECT * FROM study_demand WHERE status = 'pending' ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<StudyDemand> demands = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            if (category != null && !category.isEmpty()) {
                ps.setString(1, category);
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                demands.add(extractDemand(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return demands;
    }

    public List<StudyDemand> findByUserId(int userId) {
        String sql = "SELECT * FROM study_demand WHERE user_id = ? ORDER BY create_time DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<StudyDemand> demands = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            while (rs.next()) {
                demands.add(extractDemand(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return demands;
    }

    public boolean update(StudyDemand demand) {
        String sql = "UPDATE study_demand SET category=?, subject_tag=?, goal=?, schedule=?, location_pref=?, study_method=?, status=? WHERE demand_id=?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, demand.getCategory());
            ps.setString(2, demand.getSubjectTag());
            ps.setString(3, demand.getGoal());
            ps.setString(4, demand.getSchedule());
            ps.setString(5, demand.getLocationPref());
            ps.setString(6, demand.getStudyMethod());
            ps.setString(7, demand.getStatus());
            ps.setInt(8, demand.getDemandId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    public boolean updateStatus(int demandId, String status) {
        String sql = "UPDATE study_demand SET status=? WHERE demand_id=?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, demandId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    public boolean delete(int demandId) {
        String sql = "DELETE FROM study_demand WHERE demand_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, demandId);

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps);
        }
        return false;
    }

    private StudyDemand extractDemand(ResultSet rs) throws SQLException {
        StudyDemand demand = new StudyDemand();
        demand.setDemandId(rs.getInt("demand_id"));
        demand.setUserId(rs.getInt("user_id"));
        demand.setCategory(rs.getString("category"));
        demand.setSubjectTag(rs.getString("subject_tag"));
        demand.setGoal(rs.getString("goal"));
        demand.setSchedule(rs.getString("schedule"));
        demand.setLocationPref(rs.getString("location_pref"));
        demand.setStudyMethod(rs.getString("study_method"));
        demand.setStatus(rs.getString("status"));
        demand.setCreateTime(rs.getTimestamp("create_time"));
        try { demand.setExpireTime(rs.getTimestamp("expire_time")); } catch (SQLException e) { /* 列可能不存在 */ }
        return demand;
    }
}
