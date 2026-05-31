<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>我的搭子 - 校园学习搭子匹配系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Microsoft YaHei', Arial, sans-serif; background: #f5f5f5; height: 100vh; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { font-size: 20px; }
        .user-info span { margin-right: 15px; }
        .header a { color: white; text-decoration: none; }
        .main-container { display: flex; height: calc(100vh - 60px); }
        .sidebar { width: 300px; background: white; border-right: 1px solid #eee; overflow-y: auto; }
        .sidebar-title { padding: 20px; border-bottom: 1px solid #eee; font-weight: bold; color: #333; }
        .partner-item { padding: 15px 20px; border-bottom: 1px solid #eee; cursor: pointer; transition: all 0.3s; }
        .partner-item:hover, .partner-item.active { background: #f5f5f5; }
        .partner-item .name { font-weight: bold; color: #333; margin-bottom: 5px; }
        .partner-item .last-msg { color: #666; font-size: 13px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .chat-area { flex: 1; display: flex; flex-direction: column; background: #f9f9f9; }
        .chat-header { padding: 20px; background: white; border-bottom: 1px solid #eee; font-weight: bold; color: #333; }
        .chat-messages { flex: 1; overflow-y: auto; padding: 20px; }
        .message { margin-bottom: 15px; display: flex; }
        .message.sent { justify-content: flex-end; }
        .message.received { justify-content: flex-start; }
        .message .bubble { max-width: 70%; padding: 10px 15px; border-radius: 10px; }
        .message.sent .bubble { background: #667eea; color: white; border-bottom-right-radius: 0; }
        .message.received .bubble { background: white; color: #333; border-bottom-left-radius: 0; }
        .message .time { font-size: 11px; color: #999; margin-top: 5px; }
        .chat-input { padding: 20px; background: white; border-top: 1px solid #eee; display: flex; gap: 10px; }
        .chat-input input { flex: 1; padding: 10px 15px; border: 1px solid #ddd; border-radius: 5px; }
        .chat-input button { padding: 10px 30px; background: #667eea; color: white; border: none; border-radius: 5px; cursor: pointer; }
        .chat-input button:hover { background: #5568d3; }
        .empty-chat { flex: 1; display: flex; align-items: center; justify-content: center; color: #999; }
        .no-partner { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; color: #666; }
        .no-partner p { margin-top: 10px; }
        .no-partner a { color: #667eea; text-decoration: none; }
    </style>
</head>
<body>
    <div class="header">
        <h1>校园学习搭子匹配系统</h1>
        <div class="user-info">
            <span id="userName">欢迎</span>
            <a href="login.jsp">退出</a>
        </div>
    </div>

    <div class="main-container">
        <div class="sidebar">
            <div class="sidebar-title">我的学习搭子</div>
            <div id="partnerList">
                <div class="partner-item">
                    <div class="name">张三</div>
                    <div class="last-msg">一起加油！</div>
                </div>
                <div class="partner-item">
                    <div class="name">李四</div>
                    <div class="last-msg">好的，明天见！</div>
                </div>
            </div>
        </div>

        <div class="chat-area">
            <div id="chatContent" class="no-partner">
                <div style="font-size: 48px;">💬</div>
                <p>请选择一位学习搭子开始聊天</p>
                <p><a href="demands.jsp">去找搭子</a></p>
            </div>

            <div id="chatInputArea" class="chat-input" style="display: none;">
                <input type="text" id="messageInput" placeholder="输入消息..." onkeypress="handleKeyPress(event)">
                <button onclick="sendMessage()">发送</button>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        var currentPartnerId = null;
        var currentUserId = null;

        $(document).ready(function() {
            $.ajax({
                url: 'user',
                type: 'POST',
                data: { action: 'getCurrentUser' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        $('#userName').text(result.data.name);
                        currentUserId = result.data.userId;
                    }
                }
            });

            $('.partner-item').click(function() {
                $('.partner-item').removeClass('active');
                $(this).addClass('active');
            });
        });

        function selectPartner(userId, userName) {
            currentPartnerId = userId;
            $('#chatContent').removeClass('no-partner').html('<div class="loading">加载聊天记录...</div>');
            $('#chatInputArea').show();
            $('#chatContent').html('');

            loadChatHistory(userId);
        }

        function loadChatHistory(partnerId) {
            $.ajax({
                url: 'chat',
                type: 'POST',
                data: { action: 'history', partnerId: partnerId },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        renderMessages(result.data);
                    }
                }
            });
        }

        function renderMessages(messages) {
            if (!messages || messages.length === 0) {
                $('#chatContent').html('<div style="text-align: center; color: #999; padding: 50px;">开始你们的对话吧！</div>');
                return;
            }

            var html = '';
            messages.forEach(function(msg) {
                var isSent = msg.senderId == currentUserId;
                html += '<div class="message ' + (isSent ? 'sent' : 'received') + '">';
                html += '<div class="bubble">';
                html += '<div>' + msg.content + '</div>';
                html += '<div class="time">' + formatTime(msg.sendTime) + '</div>';
                html += '</div>';
                html += '</div>';
            });
            $('#chatContent').html(html);
            $('#chatContent').scrollTop($('#chatContent')[0].scrollHeight);
        }

        function sendMessage() {
            var content = $('#messageInput').val().trim();
            if (!content || !currentPartnerId) return;

            $.ajax({
                url: 'chat',
                type: 'POST',
                data: { action: 'send', receiverId: currentPartnerId, content: content },
                success: function(response) {
                    $('#messageInput').val('');
                    loadChatHistory(currentPartnerId);
                }
            });
        }

        function handleKeyPress(event) {
            if (event.key === 'Enter') {
                sendMessage();
            }
        }

        function formatTime(timeStr) {
            if (!timeStr) return '';
            var date = new Date(timeStr);
            return date.toLocaleString();
        }

        // 轮询新消息
        setInterval(function() {
            if (currentPartnerId) {
                loadChatHistory(currentPartnerId);
            }
        }, 5000);
    </script>
</body>
</html>
