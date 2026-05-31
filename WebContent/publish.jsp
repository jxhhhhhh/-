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
    <title>发布需求 - 校园学习搭子匹配系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Microsoft YaHei', Arial, sans-serif; background: #f5f5f5; }
        .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { font-size: 20px; }
        .header a { color: white; text-decoration: none; }
        .main-content { padding: 30px; max-width: 800px; margin: 0 auto; }
        .form-card { background: white; padding: 40px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .form-title { text-align: center; margin-bottom: 30px; }
        .form-title h2 { color: #333; margin-bottom: 10px; }
        .form-title p { color: #666; font-size: 14px; }
        .form-group { margin-bottom: 25px; }
        .form-group label { display: block; color: #333; margin-bottom: 10px; font-weight: bold; }
        .form-group label .required { color: #ff4757; }
        .form-group input, .form-group select, .form-group textarea { width: 100%; padding: 12px; border: 1px solid #ddd; border-radius: 5px; font-size: 14px; }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus { outline: none; border-color: #667eea; }
        .form-group textarea { resize: vertical; min-height: 100px; }
        .subject-tags { display: flex; flex-wrap: wrap; gap: 10px; }
        .subject-tag { padding: 8px 20px; border: 1px solid #ddd; border-radius: 20px; cursor: pointer; font-size: 14px; transition: all 0.3s; }
        .subject-tag:hover { border-color: #667eea; }
        .subject-tag.selected { background: #667eea; color: white; border-color: #667eea; }
        .category-tags { display: flex; flex-wrap: wrap; gap: 10px; }
        .category-tag { padding: 8px 20px; border: 1px solid #ddd; border-radius: 20px; cursor: pointer; font-size: 14px; transition: all 0.3s; }
        .category-tag:hover { border-color: #667eea; }
        .category-tag.selected { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; border-color: #667eea; }
        .form-row { display: flex; gap: 20px; }
        .form-row .form-group { flex: 1; }
        .btn-submit { width: 100%; padding: 15px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; border: none; border-radius: 5px; font-size: 16px; cursor: pointer; margin-top: 20px; }
        .btn-submit:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(102,126,234,0.4); }
        .btn-back { display: inline-block; margin-bottom: 20px; color: #667eea; text-decoration: none; }
        .btn-back:hover { text-decoration: underline; }
        .hint { font-size: 12px; color: #999; margin-top: 5px; }
        input[type="hidden"] { display: none; }
    </style>
</head>
<body>
    <div class="header">
        <h1>校园学习搭子匹配系统</h1>
        <a href="demands.jsp">返回需求广场</a>
    </div>

    <div class="main-content">
        <a href="demands.jsp" class="btn-back">← 返回需求广场</a>

        <div class="form-card">
            <div class="form-title">
                <h2>发布搭子需求</h2>
                <p>描述你的目标，找到志同道合的搭子</p>
            </div>

            <form id="publishForm">
                <!-- 分类选择 -->
                <div class="form-group">
                    <label>选择搭子类型 <span class="required">*</span></label>
                    <div class="category-tags" id="categoryContainer">
                        <span class="category-tag" data-value="学习">📚 学习</span>
                        <span class="category-tag" data-value="运动">⚽ 运动</span>
                        <span class="category-tag" data-value="竞赛">🏆 竞赛</span>
                        <span class="category-tag" data-value="考研">📖 考研</span>
                        <span class="category-tag" data-value="留学">🌍 留学</span>
                        <span class="category-tag" data-value="兴趣">🎨 兴趣</span>
                        <span class="category-tag" data-value="求职">💼 求职</span>
                        <span class="category-tag" data-value="其他">📌 其他</span>
                    </div>
                    <input type="hidden" id="category" name="category" required>
                </div>

                <!-- 学科/标签选择 -->
                <div class="form-group">
                    <label>选择具体标签 <span class="required">*</span></label>
                    <div class="subject-tags" id="subjectTagsContainer">
                        <!-- 学习类 -->
                        <span class="subject-tag" data-value="Java">Java</span>
                        <span class="subject-tag" data-value="Python">Python</span>
                        <span class="subject-tag" data-value="数据结构">数据结构</span>
                        <span class="subject-tag" data-value="算法">算法</span>
                        <span class="subject-tag" data-value="机器学习">机器学习</span>
                        <span class="subject-tag" data-value="深度学习">深度学习</span>
                        <span class="subject-tag" data-value="数学">数学</span>
                        <span class="subject-tag" data-value="英语">英语</span>
                        <span class="subject-tag" data-value="物理">物理</span>
                        <!-- 运动类 -->
                        <span class="subject-tag" data-value="篮球">篮球</span>
                        <span class="subject-tag" data-value="足球">足球</span>
                        <span class="subject-tag" data-value="跑步">跑步</span>
                        <span class="subject-tag" data-value="健身">健身</span>
                        <span class="subject-tag" data-value="羽毛球">羽毛球</span>
                        <!-- 竞赛类 -->
                        <span class="subject-tag" data-value="ACM">ACM</span>
                        <span class="subject-tag" data-value="数学建模">数学建模</span>
                        <span class="subject-tag" data-value="程序设计">程序设计</span>
                        <!-- 其他 -->
                        <span class="subject-tag" data-value="考研英语">考研英语</span>
                        <span class="subject-tag" data-value="考研数学">考研数学</span>
                        <span class="subject-tag" data-value="英语口语">英语口语</span>
                        <span class="subject-tag" data-value="日语">日语</span>
                        <span class="subject-tag" data-value="音乐">音乐</span>
                        <span class="subject-tag" data-value="摄影">摄影</span>
                        <span class="subject-tag" data-value="秋招">秋招</span>
                        <span class="subject-tag" data-value="实习">实习</span>
                    </div>
                    <input type="hidden" id="subjectTag" name="subjectTag" required>
                </div>

                <div class="form-group">
                    <label>目标描述 <span class="required">*</span></label>
                    <textarea id="goal" name="goal" placeholder="详细描述你的目标和计划，例如：我想找一个一起准备秋招的学习搭子，每周三次一起刷算法题..." required></textarea>
                    <div class="hint">描述越详细，越容易找到合适的搭子！建议至少20个字</div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>时间安排 <span class="required">*</span></label>
                        <input type="text" id="schedule" name="schedule" placeholder="例如：周一至周五晚上7-9点" required>
                    </div>
                    <div class="form-group">
                        <label>位置偏好</label>
                        <select id="locationPref" name="locationPref">
                            <option value="">不限制</option>
                            <option value="图书馆">图书馆</option>
                            <option value="教学楼">教学楼</option>
                            <option value="实验室">实验室</option>
                            <option value="自习室">自习室</option>
                            <option value="体育馆">体育馆</option>
                            <option value="操场">操场</option>
                            <option value="食堂">食堂</option>
                            <option value="线上">线上</option>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label>互动方式</label>
                    <select id="studyMethod" name="studyMethod">
                        <option value="">不限制</option>
                        <option value="讨论">讨论型 - 喜欢互相讨论</option>
                        <option value="安静">安静型 - 各自专注</option>
                        <option value="混合">混合型 - 先讨论后独立</option>
                    </select>
                </div>

                <button type="submit" class="btn-submit">发布需求</button>
            </form>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.6.4/jquery.min.js"></script>
    <script>
        var selectedCategory = null;
        var selectedTag = null;

        $(document).ready(function() {
            // 分类选择
            $('.category-tag').click(function() {
                $('.category-tag').removeClass('selected');
                $(this).addClass('selected');
                selectedCategory = $(this).data('value');
                $('#category').val(selectedCategory);
            });

            // 标签选择
            $('.subject-tag').click(function() {
                $('.subject-tag').removeClass('selected');
                $(this).addClass('selected');
                selectedTag = $(this).data('value');
                $('#subjectTag').val(selectedTag);
            });

            // 表单提交
            $('#publishForm').submit(function(e) {
                e.preventDefault();

                if (!selectedCategory) {
                    alert('请选择搭子类型');
                    return;
                }

                if (!selectedTag) {
                    alert('请选择具体标签');
                    return;
                }

                var formData = {
                    action: 'publish',
                    category: selectedCategory,
                    subjectTag: selectedTag,
                    goal: $('#goal').val(),
                    schedule: $('#schedule').val(),
                    locationPref: $('#locationPref').val(),
                    studyMethod: $('#studyMethod').val()
                };

                $.ajax({
                    url: 'demand',
                    type: 'POST',
                    data: formData,
                    success: function(response) {
                        var result = JSON.parse(response);
                        if (result.code === 200) {
                            alert('发布成功！');
                            window.location.href = 'demands.jsp';
                        } else {
                            alert(result.message || '发布失败，请重试');
                        }
                    },
                    error: function() {
                        alert('请求失败，请检查网络连接');
                    }
                });
            });
        });
    </script>
</body>
</html>
