<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campus.studybuddy.model.User" %>
<%! String h(String s){if(s==null)return"";return s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;").replace("'","&#39;");} %>
<%
    User me = (User) session.getAttribute("user");
    if (me == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>发布需求 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root{--ink:#1a1008;--paper:#f5f0e8;--warm:#e8dcc8;--accent:#c84b2a;--accent2:#2a7a5c;--gold:#d4a94a;--muted:#8a7a6a;--card:#faf7f2;--border:#d8cfc0;}
  *{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Noto Serif SC',serif;background:var(--paper);color:var(--ink);min-height:100vh;}
  nav{display:flex;align-items:center;justify-content:space-between;padding:18px 48px;border-bottom:2px solid var(--ink);background:var(--paper);position:sticky;top:0;z-index:100;}
  .logo{font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;letter-spacing:.05em;color:var(--ink);text-decoration:none;}
  .logo span{color:var(--accent);}
  nav ul{display:flex;gap:28px;list-style:none;align-items:center;}
  nav ul a{text-decoration:none;color:var(--ink);font-size:.88rem;letter-spacing:.04em;transition:color .2s;position:relative;}
  nav ul a::after{content:'';position:absolute;bottom:-3px;left:0;width:0;height:2px;background:var(--accent);transition:width .25s;}
  nav ul a:hover{color:var(--accent);}nav ul a:hover::after{width:100%;}
  .nav-cta{background:var(--ink);color:var(--paper)!important;padding:7px 18px;border-radius:2px;font-size:.82rem!important;transition:background .2s!important;}
  .nav-cta:hover{background:var(--accent)!important;}.nav-cta::after{display:none!important;}
  .user-badge{font-family:'Space Mono',monospace;font-size:.75rem;color:var(--muted);letter-spacing:.04em;}

  .page{max-width:720px;margin:0 auto;padding:40px 48px;}
  .back-link{display:inline-flex;align-items:center;gap:6px;color:var(--muted);text-decoration:none;font-size:.85rem;font-family:'Space Mono',monospace;margin-bottom:24px;transition:color .15s;}
  .back-link:hover{color:var(--accent);}

  .card{background:var(--card);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:44px 40px 36px;}
  .card-head{margin-bottom:32px;border-bottom:2px solid var(--ink);padding-bottom:20px;}
  .eyebrow{font-family:'Space Mono',monospace;font-size:.7rem;letter-spacing:.15em;text-transform:uppercase;color:var(--accent);margin-bottom:10px;}
  .card-head h2{font-size:1.6rem;font-weight:700;letter-spacing:-.02em;margin-bottom:4px;}
  .card-head p{font-size:.85rem;color:var(--muted);}

  .section-sep{display:flex;align-items:center;gap:12px;margin:24px 0 14px;font-family:'Space Mono',monospace;font-size:.68rem;letter-spacing:.12em;text-transform:uppercase;color:var(--muted);}
  .section-sep::before,.section-sep::after{content:'';flex:1;height:1px;background:var(--border);}

  .chip-group{display:flex;flex-wrap:wrap;gap:8px;}
  .chip{
    font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.04em;
    padding:6px 14px;border:1.5px solid var(--ink);background:var(--paper);
    cursor:pointer;transition:all .15s;border-radius:2px;color:var(--ink);user-select:none;
  }
  .chip:hover{background:var(--warm);}
  .chip.active{background:var(--ink);color:var(--paper);}
  .chip.green.active{background:var(--accent2);border-color:var(--accent2);}
  .error-tip{font-size:.75rem;color:var(--accent);margin-top:5px;display:none;}
  .error-tip.show{display:block;}

  .form-group{margin-bottom:18px;}
  .form-group label{display:block;font-size:.8rem;font-weight:700;letter-spacing:.06em;margin-bottom:8px;}
  .form-group label .req{color:var(--accent);}
  .form-group input,.form-group select,.form-group textarea{
    width:100%;padding:11px 14px;border:2px solid var(--ink);background:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.9rem;color:var(--ink);
    outline:none;transition:box-shadow .2s;border-radius:2px;
  }
  .form-group input:focus,.form-group select:focus,.form-group textarea:focus{box-shadow:4px 4px 0 var(--ink);}
  .form-group textarea{resize:vertical;min-height:100px;}
  .hint{font-size:.75rem;color:var(--muted);margin-top:5px;font-family:'Space Mono',monospace;}
  .form-row{display:grid;grid-template-columns:1fr 1fr;gap:16px;}

  .alert-box{border:2px solid var(--accent);background:#fdf0ec;padding:10px 14px;font-size:.85rem;color:var(--accent);margin-bottom:16px;display:none;}
  .alert-box.show{display:block;}

  .btn-primary{
    width:100%;padding:13px;background:var(--ink);color:var(--paper);
    border:2px solid var(--ink);font-family:'Noto Serif SC',serif;
    font-size:1rem;font-weight:700;cursor:pointer;
    transition:background .2s,color .2s;border-radius:2px;letter-spacing:.04em;margin-top:8px;
  }
  .btn-primary:hover{background:var(--accent);border-color:var(--accent);}
  .btn-primary.loading{opacity:.6;pointer-events:none;}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="index.jsp">首页</a></li>
    <li><a href="demands.jsp">需求广场</a></li>
    <li><a href="group.jsp">学习小组</a></li>
    <li><a href="match.jsp">智能匹配</a></li>
    <li><a href="chat.jsp">聊天</a></li>
    <li><a href="profile.jsp">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="page">
  <a href="demands.jsp" class="back-link">← 返回需求广场</a>
  <div class="card">
    <div class="card-head">
      <div class="eyebrow">Publish Demand</div>
      <h2>发布搭子需求</h2>
      <p>描述你的目标，让合适的搭子主动找到你</p>
    </div>

    <div class="alert-box" id="alertBox"></div>

    <form id="publishForm" novalidate>
      <div class="section-sep">搭子类型</div>
      <div class="chip-group" id="catGroup">
        <span class="chip" data-val="学习">📚 学习</span>
        <span class="chip" data-val="竞赛">🏆 竞赛</span>
        <span class="chip" data-val="考研">📖 考研</span>
        <span class="chip" data-val="运动">⚽ 运动</span>
        <span class="chip" data-val="留学">🌍 留学</span>
        <span class="chip" data-val="兴趣">🎨 兴趣</span>
        <span class="chip" data-val="求职">💼 求职</span>
        <span class="chip" data-val="其他">📌 其他</span>
      </div>
      <div class="error-tip" id="catErr">请选择搭子类型</div>
      <input type="hidden" id="category">

      <div class="section-sep">学科 / 标签</div>
      <div class="chip-group" id="tagGroup">
        <span class="chip green" data-val="Java">Java</span>
        <span class="chip green" data-val="Python">Python</span>
        <span class="chip green" data-val="算法">算法</span>
        <span class="chip green" data-val="数据结构">数据结构</span>
        <span class="chip green" data-val="机器学习">机器学习</span>
        <span class="chip green" data-val="数学">数学</span>
        <span class="chip green" data-val="英语">英语</span>
        <span class="chip green" data-val="物理">物理</span>
        <span class="chip green" data-val="考研数学">考研数学</span>
        <span class="chip green" data-val="考研英语">考研英语</span>
        <span class="chip green" data-val="ACM">ACM</span>
        <span class="chip green" data-val="数学建模">数学建模</span>
        <span class="chip green" data-val="篮球">篮球</span>
        <span class="chip green" data-val="跑步">跑步</span>
        <span class="chip green" data-val="健身">健身</span>
        <span class="chip green" data-val="秋招">秋招</span>
        <span class="chip green" data-val="音乐">音乐</span>
        <span class="chip green" data-val="摄影">摄影</span>
      </div>
      <div class="error-tip" id="tagErr">请选择学科标签</div>
      <input type="hidden" id="subjectTag">

      <div class="section-sep">需求详情</div>
      <div class="form-group">
        <label>目标描述 <span class="req">*</span></label>
        <textarea id="goal" placeholder="详细描述你的目标和计划，例如：想找一起备战秋招的搭子，每周三次一起刷算法题，互相讲解…"></textarea>
        <div class="hint">建议 20 字以上，描述越详细越容易匹配</div>
        <div class="error-tip" id="goalErr">请填写目标描述（至少 10 字）</div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>时间安排</label>
          <input type="text" id="schedule" placeholder="如：周一至周五晚上 7-9 点（选填）">
        </div>
        <div class="form-group">
          <label>位置偏好</label>
          <select id="locationPref">
            <option value="">不限制</option>
            <option>图书馆</option><option>教学楼</option>
            <option>实验室</option><option>自习室</option>
            <option>体育馆</option><option>操场</option><option>线上</option>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label>互动方式</label>
        <select id="studyMethod">
          <option value="">不限制</option>
          <option value="讨论">讨论型 — 喜欢互相讨论</option>
          <option value="安静">安静型 — 各自专注</option>
          <option value="混合">混合型 — 先讨论后独立</option>
        </select>
      </div>

      <button type="submit" class="btn-primary" id="submitBtn">发布需求 →</button>
    </form>
  </div>
</div>

<div id="logoutModal" style="display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;">
  <div style="background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:40px 48px;text-align:center;min-width:280px;">
    <div style="font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.12em;color:var(--muted);margin-bottom:10px;">GOODBYE</div>
    <div style="font-size:1.15rem;font-weight:700;margin-bottom:6px;">已退出登录</div>
    <div style="font-size:.85rem;color:var(--muted);">正在返回首页…</div>
  </div>
</div>

<script>
  function doLogout(e) {
    e.preventDefault();
    fetch('user', {method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'action=logout'})
      .finally(function() {
        var m = document.getElementById('logoutModal');
        m.style.display = 'flex';
        setTimeout(function() { window.location.href = 'index.jsp'; }, 1500);
      });
  }
  var selCat='',selTag='';
  document.getElementById('catGroup').addEventListener('click',function(e){
    var c=e.target.closest('.chip');if(!c)return;
    document.querySelectorAll('#catGroup .chip').forEach(function(x){x.classList.remove('active');});
    c.classList.add('active');selCat=c.dataset.val;document.getElementById('category').value=selCat;
    document.getElementById('catErr').classList.remove('show');
  });
  document.getElementById('tagGroup').addEventListener('click',function(e){
    var c=e.target.closest('.chip');if(!c)return;
    document.querySelectorAll('#tagGroup .chip').forEach(function(x){x.classList.remove('active');});
    c.classList.add('active');selTag=c.dataset.val;document.getElementById('subjectTag').value=selTag;
    document.getElementById('tagErr').classList.remove('show');
  });
  var ab=document.getElementById('alertBox');
  function showAlert(m){ab.textContent=m;ab.classList.add('show');}
  function hideAlert(){ab.classList.remove('show');}
  document.getElementById('publishForm').addEventListener('submit',function(e){
    e.preventDefault();hideAlert();var ok=true;
    if(!selCat){document.getElementById('catErr').classList.add('show');ok=false;}
    if(!selTag){document.getElementById('tagErr').classList.add('show');ok=false;}
    var goal=document.getElementById('goal').value.trim();
    if(goal.length<10){document.getElementById('goalErr').classList.add('show');ok=false;}else{document.getElementById('goalErr').classList.remove('show');}
    var sched=document.getElementById('schedule').value.trim();
    if(!ok)return;
    var btn=document.getElementById('submitBtn');btn.textContent='发布中…';btn.classList.add('loading');
    fetch('demand',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({action:'publish',category:selCat,subjectTag:selTag,goal:goal,schedule:sched,locationPref:document.getElementById('locationPref').value,studyMethod:document.getElementById('studyMethod').value}).toString()})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code===200){btn.textContent='✓ 发布成功，跳转中…';setTimeout(function(){window.location.href='demands.jsp';},700);}
      else{showAlert(d.message||'发布失败');btn.textContent='发布需求 →';btn.classList.remove('loading');}
    })
    .catch(function(){showAlert('网络请求失败');btn.textContent='发布需求 →';btn.classList.remove('loading');});
  });
</script>
</body>
</html>
