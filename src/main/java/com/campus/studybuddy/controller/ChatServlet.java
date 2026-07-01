package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.ChatDAO;
import com.campus.studybuddy.dao.MatchRecordDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.ChatMessage;
import com.campus.studybuddy.model.MatchRecord;
import com.campus.studybuddy.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/chat")
public class ChatServlet extends BaseServlet {
    private final ChatDAO chatDAO = new ChatDAO();
    private final UserDAO userDAO = new UserDAO();
    private final MatchRecordDAO matchRecordDAO = new MatchRecordDAO();
    private final Gson gson = new Gson();

    /** 清除敏感字段 */
    private User sanitize(User user) {
        if (user == null) return null;
        user.setPassword(null);
        return user;
    }

    public String send(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String receiverIdStr = req.getParameter("receiverId");
        String content = req.getParameter("content");
        Map<String, Object> map = new HashMap<>();

        // 校验消息内容
        if (content == null || content.trim().isEmpty()) {
            map.put("code", 400);
            map.put("message", "消息不能为空");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }
        if (content.length() > 2000) {
            map.put("code", 400);
            map.put("message", "消息过长，最多 2000 字");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        int receiverId;
        try {
            receiverId = Integer.parseInt(receiverIdStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：两人之间必须有匹配记录才能聊天
        MatchRecord match = matchRecordDAO.findActiveByUsers(user.getUserId(), receiverId);
        if (match == null) {
            map.put("code", 403);
            map.put("message", "只能与你的学习搭子聊天");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        ChatMessage message = new ChatMessage();
        message.setSenderId(user.getUserId());
        message.setReceiverId(receiverId);
        message.setContent(content.trim());
        message.setMessageType("text");

        int messageId = chatDAO.insert(message);

        if (messageId > 0) {
            map.put("code", 200);
            map.put("message", "发送成功");
            map.put("data", messageId);
        } else {
            map.put("code", 400);
            map.put("message", "发送失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String history(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String partnerIdStr = req.getParameter("partnerId");
        Map<String, Object> map = new HashMap<>();

        int partnerId;
        try {
            partnerId = Integer.parseInt(partnerIdStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 校验：查看聊天记录也需要匹配关系
        MatchRecord match = matchRecordDAO.findActiveByUsers(user.getUserId(), partnerId);
        if (match == null) {
            map.put("code", 403);
            map.put("message", "只能查看与学习搭子的聊天记录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 自动标记对方发给我的消息为已读
        chatDAO.markAsReadByPair(user.getUserId(), partnerId);

        // SQL 层面已限制返回最近 200 条消息
        List<ChatMessage> messages = chatDAO.findByUsers(user.getUserId(), partnerId);

        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", messages);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 获取聊天搭子列表（含未读数和最后消息预览）
     */
    public String myPartners(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 从匹配记录中获取搭子列表（而非从聊天记录反推）
        List<MatchRecord> records = matchRecordDAO.findByUserId(user.getUserId());

        // 收集所有活跃搭子 ID
        List<Integer> partnerIds = new ArrayList<>();
        for (MatchRecord r : records) {
            if (!"active".equals(r.getStatus())) continue;
            int partnerId = (r.getUserAId() == user.getUserId()) ? r.getUserBId() : r.getUserAId();
            if (!partnerIds.contains(partnerId)) partnerIds.add(partnerId);
        }

        // 批量查询（解决 N+1）
        Map<Integer, User> userMap = userDAO.findByIds(partnerIds);
        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd HH:mm");

        List<Map<String, Object>> partners = new ArrayList<>();
        for (int pid : partnerIds) {
            User partner = userMap.get(pid);
            if (partner == null) continue;
            sanitize(partner);

            Map<String, Object> item = new HashMap<>();
            item.put("userId", partner.getUserId());
            item.put("name", partner.getName());
            item.put("department", partner.getDepartment());
            item.put("grade", partner.getGrade());
            item.put("subjectTags", partner.getSubjectTags());
            item.put("reputation", partner.getReputation());

            // 获取未读消息数
            int unreadCount = chatDAO.getUnreadCount(user.getUserId(), pid);
            item.put("unreadCount", unreadCount);

            // 获取最后一条消息预览
            ChatMessage lastMsg = chatDAO.getLastMessage(user.getUserId(), pid);
            if (lastMsg != null) {
                String preview = lastMsg.getContent();
                if (preview != null && preview.length() > 30) {
                    preview = preview.substring(0, 30) + "…";
                }
                item.put("lastMessage", preview);
                item.put("lastTime", lastMsg.getSendTime() != null ? sdf.format(lastMsg.getSendTime()) : "");
                item.put("lastSenderId", lastMsg.getSenderId());
            } else {
                item.put("lastMessage", "");
                item.put("lastTime", "");
                item.put("lastSenderId", 0);
            }

            partners.add(item);
        }

        // 按最后消息时间排序（有消息的在前，按时间倒序）
        partners.sort((a, b) -> {
            String ta = (String) a.get("lastTime");
            String tb = (String) b.get("lastTime");
            boolean aEmpty = ta == null || ta.isEmpty();
            boolean bEmpty = tb == null || tb.isEmpty();
            if (aEmpty && bEmpty) return 0;
            if (aEmpty) return 1;
            if (bEmpty) return -1;
            return tb.compareTo(ta);
        });

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", partners);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }
}
