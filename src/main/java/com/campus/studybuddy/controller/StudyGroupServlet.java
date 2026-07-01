package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.StudyGroupDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.StudyGroup;
import com.campus.studybuddy.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

@WebServlet("/group")
public class StudyGroupServlet extends BaseServlet {
    private final StudyGroupDAO groupDAO = new StudyGroupDAO();
    private final UserDAO userDAO = new UserDAO();
    private final Gson gson = new Gson();

    /** 清除敏感字段 */
    private User sanitize(User user) {
        if (user == null) return null;
        user.setPassword(null);
        return user;
    }

    /** 创建小组 */
    public String create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { writeJson(resp, 401, "请先登录"); return null; }

        String name = req.getParameter("name");
        String desc = req.getParameter("description");
        String maxStr = req.getParameter("maxMembers");

        if (name == null || name.trim().isEmpty()) { writeJson(resp, 400, "请输入小组名称"); return null; }

        StudyGroup group = new StudyGroup();
        group.setName(name.trim());
        group.setCreatorId(user.getUserId());
        group.setDescription(desc != null ? desc.trim() : "");
        try {
            group.setMaxMembers(maxStr != null && !maxStr.isEmpty() ? Integer.parseInt(maxStr) : 10);
        } catch (NumberFormatException e) {
            group.setMaxMembers(10);
        }

        int groupId = groupDAO.insert(group);
        if (groupId > 0) {
            groupDAO.joinAsCreator(groupId, user.getUserId());
            writeJson(resp, 200, "创建成功");
        } else {
            writeJson(resp, 500, "创建失败");
        }
        return null;
    }

    /** 小组列表（全部）— 批量查询创建者，解决 N+1 */
    public String list(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        int userId = user != null ? user.getUserId() : -1;

        List<StudyGroup> groups = groupDAO.findAll();

        // 批量查询创建者（解决 N+1）
        List<Integer> creatorIds = new ArrayList<>();
        for (StudyGroup g : groups) {
            if (!creatorIds.contains(g.getCreatorId())) creatorIds.add(g.getCreatorId());
        }
        Map<Integer, User> creatorMap = userDAO.findByIds(creatorIds);

        List<Map<String, Object>> result = new ArrayList<>();
        for (StudyGroup g : groups) {
            Map<String, Object> item = groupToMap(g, creatorMap.get(g.getCreatorId()));
            item.put("joined", userId > 0 && groupDAO.isMember(g.getGroupId(), userId));
            result.add(item);
        }
        Map<String, Object> map = new HashMap<>();
        map.put("code", 200); map.put("data", result);
        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /** 我加入的小组 — 批量查询创建者 */
    public String myGroups(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { writeJson(resp, 401, "请先登录"); return null; }

        List<StudyGroup> groups = groupDAO.findByUserId(user.getUserId());

        // 批量查询创建者
        List<Integer> creatorIds = new ArrayList<>();
        for (StudyGroup g : groups) {
            if (!creatorIds.contains(g.getCreatorId())) creatorIds.add(g.getCreatorId());
        }
        Map<Integer, User> creatorMap = userDAO.findByIds(creatorIds);

        List<Map<String, Object>> result = new ArrayList<>();
        for (StudyGroup g : groups) {
            Map<String, Object> item = groupToMap(g, creatorMap.get(g.getCreatorId()));
            item.put("isCreator", g.getCreatorId() == user.getUserId());
            result.add(item);
        }
        Map<String, Object> map = new HashMap<>();
        map.put("code", 200); map.put("data", result);
        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /** 小组详情（含成员列表）— 批量查询成员 */
    public String detail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int groupId;
        try {
            groupId = Integer.parseInt(req.getParameter("groupId"));
        } catch (NumberFormatException e) {
            writeJson(resp, 400, "参数错误"); return null;
        }

        StudyGroup group = groupDAO.findById(groupId);
        if (group == null) { writeJson(resp, 404, "小组不存在"); return null; }

        // 批量查询成员（解决 N+1）
        List<Integer> memberIds = groupDAO.getMemberIds(groupId);
        Map<Integer, User> memberMap = userDAO.findByIds(memberIds);
        List<User> members = new ArrayList<>();
        for (int uid : memberIds) {
            User u = memberMap.get(uid);
            if (u != null) members.add(sanitize(u));
        }

        User creator = memberMap.get(group.getCreatorId());
        if (creator == null) creator = userDAO.findById(group.getCreatorId());

        Map<String, Object> data = groupToMap(group, creator);
        data.put("creator", creator != null ? sanitize(creator) : null);
        data.put("members", members);

        HttpSession session = req.getSession();
        User me = (User) session.getAttribute("user");
        if (me != null) {
            data.put("joined", groupDAO.isMember(groupId, me.getUserId()));
            data.put("isCreator", group.getCreatorId() == me.getUserId());
        }

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200); map.put("data", data);
        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /** 加入小组 */
    public String join(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { writeJson(resp, 401, "请先登录"); return null; }

        int groupId;
        try {
            groupId = Integer.parseInt(req.getParameter("groupId"));
        } catch (NumberFormatException e) {
            writeJson(resp, 400, "参数错误"); return null;
        }

        StudyGroup group = groupDAO.findById(groupId);
        if (group == null) { writeJson(resp, 404, "小组不存在"); return null; }

        if (groupDAO.isMember(groupId, user.getUserId())) {
            writeJson(resp, 400, "你已经是小组成员"); return null;
        }
        int count = groupDAO.getMemberCount(groupId);
        if (count >= group.getMaxMembers()) {
            writeJson(resp, 400, "小组已满员"); return null;
        }

        boolean ok = groupDAO.join(groupId, user.getUserId());
        writeJson(resp, ok ? 200 : 500, ok ? "加入成功" : "加入失败");
        return null;
    }

    /** 退出小组 */
    public String leave(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { writeJson(resp, 401, "请先登录"); return null; }

        int groupId;
        try {
            groupId = Integer.parseInt(req.getParameter("groupId"));
        } catch (NumberFormatException e) {
            writeJson(resp, 400, "参数错误"); return null;
        }

        StudyGroup group = groupDAO.findById(groupId);
        if (group == null) { writeJson(resp, 404, "小组不存在"); return null; }
        if (group.getCreatorId() == user.getUserId()) {
            writeJson(resp, 400, "创建者不能退出，请先解散小组"); return null;
        }

        boolean ok = groupDAO.leave(groupId, user.getUserId());
        writeJson(resp, ok ? 200 : 500, ok ? "已退出" : "操作失败");
        return null;
    }

    /** 解散小组（仅创建者） */
    public String dismiss(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { writeJson(resp, 401, "请先登录"); return null; }

        int groupId;
        try {
            groupId = Integer.parseInt(req.getParameter("groupId"));
        } catch (NumberFormatException e) {
            writeJson(resp, 400, "参数错误"); return null;
        }

        StudyGroup group = groupDAO.findById(groupId);
        if (group == null) { writeJson(resp, 404, "小组不存在"); return null; }
        if (group.getCreatorId() != user.getUserId()) {
            writeJson(resp, 403, "只有创建者可以解散小组"); return null;
        }

        boolean ok = groupDAO.delete(groupId);
        writeJson(resp, ok ? 200 : 500, ok ? "已解散" : "操作失败");
        return null;
    }

    /** 带创建者信息的小组 Map（避免重复查询） */
    private Map<String, Object> groupToMap(StudyGroup g, User creator) {
        Map<String, Object> m = new HashMap<>();
        m.put("groupId", g.getGroupId());
        m.put("name", g.getName());
        m.put("creatorId", g.getCreatorId());
        m.put("description", g.getDescription());
        m.put("maxMembers", g.getMaxMembers());
        m.put("createTime", g.getCreateTime());
        m.put("memberCount", groupDAO.getMemberCount(g.getGroupId()));
        m.put("creatorName", creator != null ? creator.getName() : "未知");
        return m;
    }

    private void writeJson(HttpServletResponse resp, int code, String message) throws IOException {
        Map<String, Object> map = new HashMap<>();
        map.put("code", code); map.put("message", message);
        resp.getWriter().write(gson.toJson(map));
    }
}
