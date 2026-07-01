package com.campus.studybuddy.controller;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.lang.reflect.Method;

public class BaseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        String action = req.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "index";
        }

        // 安全校验：先检查 action 名称合法性，再进行反射调用
        if (!action.matches("^[a-zA-Z][a-zA-Z0-9]*$")) {
            try {
                resp.getWriter().write("{\"code\":400,\"message\":\"Invalid action name\"}");
            } catch (IOException ignored) {}
            return;
        }

        try {
            // 只查找当前类声明的方法（不包括继承的 doGet/doPost/service/init/destroy）
            Method method = this.getClass().getDeclaredMethod(action, HttpServletRequest.class, HttpServletResponse.class);
            method.setAccessible(true);
            method.invoke(this, req, resp);
        } catch (NoSuchMethodException e) {
            resp.getWriter().write("{\"code\":404,\"message\":\"Action not found: " + action + "\"}");
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"code\":500,\"message\":\"服务器内部错误\"}");
        }
    }
}
