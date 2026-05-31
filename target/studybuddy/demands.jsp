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
    <title>需求广场 - 校园学习搭子匹配系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Microsoft YaHei', Arial, sans-serif; background: #f5f5f5; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { font-size: 20px; }
        .user-info span { margin-right: 15px; }
        .header a { color: white; text-decoration: none; }
        .nav { background: white; padding: 15px 30px; display: flex; gap: 20px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .nav-item { padding: 10px 20px; background: #f0f0f0; border-radius: 5px; cursor: pointer; transition: all 0.3s; text-align: center; }
        .nav-item:hover { background: #667eea; color: white; }
        .nav-item .icon { font-size: 24px; margin-bottom: 5px; }
        .nav-item .text { font-size: 14px; }
        .main-content { padding: 30px; max-width: 1200px; margin: 0 auto; }
        .page-title { background: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
        .page-title h2 { color: #333; }
        .filters { background: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; display: flex; flex-wrap: wrap; gap: 15px; align-items: center; }
        .filters select, .filters input { padding: 10px; border: 1px solid #ddd; border-radius: 5px; }
        .filters button { padding: 10px 20px; background: #667eea; color: white; border: none; border-radius: 5px; cursor: pointer; }
        .category-tabs { display: flex; gap: 10px; margin-bottom: 20px; }
        .category-tab { padding: 8px 20px; background: white; border: 1px solid #ddd; border-radius: 20px; cursor: pointer; transition: all 0.3s; }
        .category-tab:hover { border-color: #667eea; }
        .category-tab.active { background: #667eea; color: white; border-color: #667eea; }
        .demand-list { background: white; padding: 30px; border-radius: 10px; }
        .demand-item { border: 1px solid #eee; padding: 20px; border-radius: 8px; margin-bottom: 15px; transition: all 0.3s; }
        .demand-item:hover { border-color: #667eea; box-shadow: 0 2px 10px rgba(102,126,234,0.2); }
        .demand-item .tags { display: flex; gap: 8px; margin-bottom: 10px; }
        .demand-item .category-tag { display: inline-block; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 3px 10px; border-radius: 3px; font-size: 12px; }
        .demand-item .subject-tag { display: inline-block; background: #f0f0f0; color: #666; padding: 3px 10px; border-radius: 3px; font-size: 12px; }
        .demand-item .title { font-size: 16px; color: #333; margin-bottom: 10px; font-weight: bold; }
        .demand-item .info { color: #666; font-size: 13px; margin-bottom: 10px; }
        .btn-match { background: #667eea; color: white; border: none; padding: 8px 20px; border-radius: 5px; cursor: pointer; }
        .btn-match:hover { background: #5568d3; }
        .publish-btn { display: inline-block; padding: 10px 20px; background: #667eea; color: white; border-radius: 5px; text-decoration: none; margin-bottom: 20px; }
        .empty-state { text-align: center; padding: 50px; color: #666; }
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

    <div class="nav">
        <div class="nav-item" onclick="location.href='index.jsp'">
            <div class="icon">🏠</div>
            <div class="text">首页</div>
        </div>
        <div class="nav-item" onclick="location.href='demands.jsp'">
            <div class="icon">📋</div>
            <div class="text">需求广场</div>
        </div>
        <div class="nav-item" onclick="location.href='match.jsp'">
            <div class="icon">🎯</div>
            <div class="text">智能匹配</div>
        </div>
        <div class="nav-item" onclick="location.href='chat.jsp'">
            <div class="icon">💬</div>
            <div class="text">我的搭子</div>
        </div>
        <div class="nav-item" onclick="location.href='profile.jsp'">
            <div class="icon">👤</div>
            <div class="text">个人中心</div>
        </div>
    </div>

    <div class="main-content">
        <a href="publish.jsp" class="publish-btn">+ 发布新需求</a>

        <!-- 分类标签 -->
        <div class="category-tabs">
            <span class="category-tab active" data-category="">📌 全部</span>
            <span class="category-tab" data-category="学习">📚 学习</span>
            <span class="category-tab" data-category="运动">⚽ 运动</span>
            <span class="category-tab" data-category="竞赛">🏆 竞赛</span>
            <span class="category-tab" data-category="考研">📖 考研</span>
            <span class="category-tab" data-category="留学">🌍 留学</span>
            <span class="category-tab" data-category="兴趣">🎨 兴趣</span>
            <span class="category-tab" data-category="求职">💼 求职</span>
        </div>

        <div class="filters">
            <input type="text" id="searchInput" placeholder="搜索学习目标...">
            <button onclick="searchDemands()">搜索</button>
        </div>

        <div class="demand-list">
            <h3 style="margin-bottom: 20px;">最新搭子需求</h3>
            <div id="demandContainer">
                <div class="empty-state">加载中...</div>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        var currentCategory = '';

        $(document).ready(function() {
            loadDemands();

            $.ajax({
                url: 'user',
                type: 'POST',
                data: { action: 'getCurrentUser' },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        $('#userName').text(result.data.name);
                    }
                }
            });

            // 分类标签点击
            $('.category-tab').click(function() {
                $('.category-tab').removeClass('active');
                $(this).addClass('active');
                currentCategory = $(this).data('category');
                loadDemands();
            });
        });

        function loadDemands() {
            $.ajax({
                url: 'demand',
                type: 'POST',
                data: { action: 'list', category: currentCategory },
                success: function(response) {
                    var result = JSON.parse(response);
                    if (result.code === 200) {
                        renderDemands(result.data);
                    }
                },
                error: function() {
                    $('#demandContainer').html('<div class="empty-state">加载失败，请刷新重试</div>');
                }
            });
        }

        function renderDemands(demands) {
            if (!demands || demands.length === 0) {
                $('#demandContainer').html('<div class="empty-state">暂无搭子需求，<a href="publish.jsp">发布一个</a></div>');
                return;
            }

            var html = '';
            demands.forEach(function(demand) {
                html += '<div class="demand-item">';
                html += '<div class="tags">';
                html += '<span class="category-tag">' + getCategoryIcon(demand.category) + ' ' + (demand.category || '') + '</span>';
                html += '<span class="subject-tag">' + (demand.subjectTag || '') + '</span>';
                html += '</div>';
                html += '<div class="title">' + (demand.goal || '') + '</div>';
                html += '<div class="info">';
                html += '发布者：' + (demand.user ? demand.user.name : '未知') + ' | ';
                html += '时间：' + (demand.schedule || '不限') + ' | ';
                html += '地点：' + (demand.locationPref || '不限');
                html += '</div>';
                html += '<button class="btn-match" onclick="sendMatchRequest(' + demand.userId + ')">发起匹配</button>';
                html += '</div>';
            });
            $('#demandContainer').html(html);
        }

        function getCategoryIcon(category) {
            var icons = {
                '学习': '📚',
                '运动': '⚽',
                '竞赛': '🏆',
                '考研': '📖',
                '留学': '🌍',
                '兴趣': '🎨',
                '求职': '💼',
                '其他': '📌'
            };
            return icons[category] || '📌';
        }

        function searchDemands() {
            var keyword = $('#searchInput').val();
            loadDemands();
        }

        function sendMatchRequest(userId) {
            if (confirm('确定要向该用户发起匹配请求吗？')) {
                $.ajax({
                    url: 'match',
                    type: 'POST',
                    data: { action: 'sendRequest', receiverId: userId, message: '我想和你成为搭子！' },
                    success: function(response) {
                        var result = JSON.parse(response);
                        alert(result.message);
                    }
                });
            }
        }
    </script>
</body>
</html>
