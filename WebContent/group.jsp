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
<title>学习小组 · StudyBuddy</title>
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
  nav ul a.active{color:var(--accent);}nav ul a.active::after{width:100%;}
  .nav-cta{background:var(--ink);color:var(--paper)!important;padding:7px 18px;border-radius:2px;font-size:.82rem!important;transition:background .2s!important;}
  .nav-cta:hover{background:var(--accent)!important;}.nav-cta::after{display:none!important;}
  .user-badge{font-family:'Space Mono',monospace;font-size:.75rem;color:var(--muted);letter-spacing:.04em;}

  .page{max-width:1200px;margin:0 auto;padding:40px 48px;}
  .toolbar{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:32px;border-bottom:2px solid var(--ink);padding-bottom:20px;}
  .toolbar h2{font-size:2rem;font-weight:700;letter-spacing:-.02em;}
  .toolbar .sub{font-family:'Space Mono',monospace;font-size:.72rem;color:var(--muted);letter-spacing:.08em;}
  .btn-create{background:var(--accent);color:var(--paper);border:2px solid var(--accent);padding:10px 22px;font-family:'Noto Serif SC',serif;font-size:.88rem;font-weight:700;cursor:pointer;border-radius:2px;transition:all .2s;letter-spacing:.04em;}
  .btn-create:hover{background:transparent;color:var(--accent);}

  /* TABS */
  .tabs{display:flex;gap:0;margin-bottom:28px;border:2px solid var(--ink);}
  .tab{flex:1;padding:12px;text-align:center;font-family:'Space Mono',monospace;font-size:.78rem;letter-spacing:.06em;cursor:pointer;transition:all .15s;border-right:2px solid var(--ink);background:var(--paper);}
  .tab:last-child{border-right:none;}
  .tab:hover{background:var(--warm);}
  .tab.active{background:var(--ink);color:var(--paper);}

  /* CARDS */
  .cards-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(320px,1fr));gap:0;border-top:2px solid var(--ink);border-left:2px solid var(--ink);}
  .group-card{background:var(--card);border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);padding:24px 28px;transition:background .2s;}
  .group-card:hover{background:var(--warm);}
  .gc-head{display:flex;align-items:center;gap:12px;margin-bottom:12px;}
  .gc-icon{width:44px;height:44px;border-radius:50%;border:2px solid var(--ink);display:flex;align-items:center;justify-content:center;font-size:1.2rem;background:var(--warm);flex-shrink:0;}
  .gc-info strong{display:block;font-size:.95rem;font-weight:700;margin-bottom:2px;}
  .gc-info span{font-size:.72rem;color:var(--muted);font-family:'Space Mono',monospace;}
  .gc-desc{font-size:.85rem;color:var(--muted);line-height:1.6;margin-bottom:14px;}
  .gc-meta{display:flex;gap:16px;font-size:.72rem;color:var(--muted);font-family:'Space Mono',monospace;margin-bottom:14px;}
  .gc-actions{display:flex;gap:8px;}
  .gc-actions button,.gc-actions a{flex:1;padding:8px;border:2px solid var(--ink);background:var(--ink);color:var(--paper);font-family:'Noto Serif SC',serif;font-size:.82rem;font-weight:700;cursor:pointer;transition:all .15s;border-radius:2px;text-align:center;text-decoration:none;}
  .gc-actions button:hover{background:var(--accent2);border-color:var(--accent2);}
  .gc-actions .btn-leave{background:var(--paper);color:var(--ink);}
  .gc-actions .btn-leave:hover{background:var(--accent);color:var(--paper);border-color:var(--accent);}
  .gc-actions .btn-dismiss{background:var(--paper);color:var(--accent);border-color:var(--accent);}
  .gc-actions .btn-dismiss:hover{background:var(--accent);color:var(--paper);}
  .gc-tag{display:inline-block;font-family:'Space Mono',monospace;font-size:.65rem;padding:2px 8px;border-radius:2px;margin-left:8px;}
  .gc-tag.creator{background:var(--accent);color:var(--paper);}
  .gc-tag.full{background:var(--muted);color:var(--paper);}

  .empty-state{padding:60px;text-align:center;color:var(--muted);grid-column:1/-1;border-right:2px solid var(--ink);border-bottom:2px solid var(--ink);}

  /* CREATE MODAL */
  .modal-overlay{display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;}
  .modal-box{background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:36px 40px;width:480px;}
  .modal-box h3{font-size:1.3rem;font-weight:700;margin-bottom:20px;}
  .modal-box .form-group{margin-bottom:14px;}
  .modal-box .form-group label{display:block;font-size:.8rem;font-weight:700;margin-bottom:6px;}
  .modal-box .form-group input,.modal-box .form-group textarea,.modal-box .form-group select{width:100%;padding:9px 12px;border:2px solid var(--ink);background:var(--card);font-family:'Noto Serif SC',serif;font-size:.88rem;outline:none;border-radius:2px;}
  .modal-box .form-group textarea{resize:vertical;min-height:60px;}
  .modal-actions{display:flex;gap:10px;margin-top:20px;}
  .modal-actions button{flex:1;padding:10px;font-family:'Noto Serif SC',serif;font-size:.88rem;font-weight:700;cursor:pointer;border:2px solid var(--ink);border-radius:2px;transition:all .15s;}
  .btn-modal-save{background:var(--ink);color:var(--paper);}
  .btn-modal-save:hover{background:var(--accent2);border-color:var(--accent2);}
  .btn-modal-cancel{background:var(--paper);color:var(--ink);}
  .btn-modal-cancel:hover{background:var(--warm);}

  .toast{position:fixed;bottom:24px;left:50%;transform:translateX(-50%);background:var(--ink);color:var(--paper);padding:10px 22px;font-size:.85rem;font-family:'Space Mono',monospace;z-index:999;opacity:0;transition:opacity .3s;pointer-events:none;border-radius:2px;}
  .toast.show{opacity:1;}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
  <ul>
    <li><a href="index.jsp">首页</a></li>
    <li><a href="demands.jsp">需求广场</a></li>
    <li><a href="match.jsp">智能匹配</a></li>
    <li><a href="group.jsp" class="active">学习小组</a></li>
    <li><a href="chat.jsp">聊天</a></li>
    <li><a href="profile.jsp">我的</a></li>
    <li><span class="user-badge"><%= h(me.getName()) %></span></li>
    <li><a href="user?action=logout" class="nav-cta" onclick="doLogout(event)">退出</a></li>
  </ul>
</nav>

<div class="page">
  <div class="toolbar">
    <div>
      <h2>学习小组</h2>
      <div class="sub">STUDY GROUPS</div>
    </div>
    <button class="btn-create" onclick="showCreate()">＋ 创建小组</button>
  </div>

  <div class="tabs">
    <div class="tab active" data-tab="all" onclick="switchTab('all')">全部小组</div>
    <div class="tab" data-tab="mine" onclick="switchTab('mine')">我的小组</div>
  </div>

  <div class="cards-grid" id="groupGrid">
    <div class="empty-state">⏳ 加载中…</div>
  </div>
</div>

<!-- CREATE MODAL -->
<div class="modal-overlay" id="createModal">
  <div class="modal-box">
    <h3>创建学习小组</h3>
    <div class="form-group">
      <label>小组名称 <span style="color:var(--accent)">*</span></label>
      <input type="text" id="gName" placeholder="如：Java秋招冲刺组">
    </div>
    <div class="form-group">
      <label>小组简介</label>
      <textarea id="gDesc" placeholder="描述小组的学习目标和方向…"></textarea>
    </div>
    <div class="form-group">
      <label>最大人数</label>
      <select id="gMax">
        <option value="5">5人</option>
        <option value="10" selected>10人</option>
        <option value="20">20人</option>
        <option value="50">50人</option>
      </select>
    </div>
    <div class="modal-actions">
      <button class="btn-modal-cancel" onclick="closeCreate()">取消</button>
      <button class="btn-modal-save" onclick="doCreate()">创建</button>
    </div>
  </div>
</div>

<div id="logoutModal" style="display:none;position:fixed;inset:0;background:rgba(26,16,8,.55);z-index:2000;align-items:center;justify-content:center;">
  <div style="background:var(--paper);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);padding:40px 48px;text-align:center;min-width:280px;">
    <div style="font-family:'Space Mono',monospace;font-size:.72rem;letter-spacing:.12em;color:var(--muted);margin-bottom:10px;">GOODBYE</div>
    <div style="font-size:1.15rem;font-weight:700;margin-bottom:6px;">已退出登录</div>
    <div style="font-size:.85rem;color:var(--muted);">正在返回首页…</div>
  </div>
</div>

<div class="toast" id="toast"></div>

<!-- GROUP DETAIL MODAL -->
<div id="detailModal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-box" style="width:520px;">
    <h3 id="detailName" style="margin-bottom:4px;"></h3>
    <div id="detailMeta" style="font-family:'Space Mono',monospace;font-size:.72rem;color:var(--muted);margin-bottom:16px;"></div>
    <div id="detailDesc" style="font-size:.88rem;color:var(--ink);line-height:1.7;margin-bottom:20px;padding-bottom:16px;border-bottom:1px solid var(--border);"></div>
    <div style="font-size:.78rem;font-weight:700;margin-bottom:10px;">成员列表</div>
    <div id="detailMembers" style="max-height:240px;overflow-y:auto;"></div>
    <div class="modal-actions">
      <button class="btn-modal-cancel" onclick="document.getElementById('detailModal').style.display='none'">关闭</button>
    </div>
  </div>
</div>

<script>
  function doLogout(e){e.preventDefault();fetch('user',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=logout'}).finally(function(){document.getElementById('logoutModal').style.display='flex';setTimeout(function(){window.location.href='index.jsp';},1500);});}
  function showToast(m){var t=document.getElementById('toast');t.textContent=m;t.classList.add('show');setTimeout(function(){t.classList.remove('show');},2500);}
  function esc(s){if(!s)return'';var d=document.createElement('div');d.appendChild(document.createTextNode(s));return d.innerHTML;}
  var colors=['#c84b2a','#2a7a5c','#d4a94a','#5c4a8a','#2a5c7a','#7a2a5c','#4a7a2a','#7a5c2a'];
  function colorFor(n){return colors[(n||'?').charCodeAt(0)%colors.length];}
  var MY_ID=<%= me.getUserId() %>,currentTab='all';

  function switchTab(tab){
    currentTab=tab;
    document.querySelectorAll('.tab').forEach(function(t){t.classList.toggle('active',t.dataset.tab===tab);});
    loadGroups();
  }

  function loadGroups(){
    var url=currentTab==='mine'?'group?action=myGroups':'group?action=list';
    fetch(url,{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'}})
    .then(function(r){return r.json();})
    .then(function(d){
      var list=d.code===200&&d.data?d.data:[];
      renderGroups(list);
    }).catch(function(){document.getElementById('groupGrid').innerHTML='<div class="empty-state">加载失败</div>';});
  }

  function renderGroups(list){
    var g=document.getElementById('groupGrid');
    if(!list.length){
      var msg=currentTab==='mine'?'你还没有加入任何小组':'暂无小组，<a href="#" onclick="showCreate();return false;" style="color:var(--accent);font-weight:700;">创建一个</a>吧';
      g.innerHTML='<div class="empty-state">'+msg+'</div>';return;
    }
    var html='';
    list.forEach(function(g2){
      var col=colorFor(g2.name);
      var isCreator=g2.creatorId===MY_ID;
      var isMine=currentTab==='mine';
      var isFull=g2.memberCount>=g2.maxMembers;
      html+='<div class="group-card">';
      html+='<div class="gc-head"><div class="gc-icon" style="border-color:'+col+'">📚</div>';
      html+='<div class="gc-info"><strong>'+esc(g2.name);
      if(isCreator)html+='<span class="gc-tag creator">创建者</span>';
      if(isFull)html+='<span class="gc-tag full">已满</span>';
      html+='</strong><span>创建者：'+esc(g2.creatorName)+' · '+g2.memberCount+'/'+g2.maxMembers+'人</span></div></div>';
      if(g2.description)html+='<div class="gc-desc">'+esc(g2.description)+'</div>';
      html+='<div class="gc-actions">';
      if(isMine){
        if(isCreator){
          html+='<button onclick="dismissGroup('+g2.groupId+')">解散</button>';
        } else {
          html+='<button class="btn-leave" onclick="leaveGroup('+g2.groupId+')">退出小组</button>';
        }
        html+='<button onclick="showGroupDetail('+g2.groupId+')">详情</button>';
      } else if(g2.joined){
        html+='<button style="background:var(--gold);border-color:var(--gold);cursor:default;" disabled>已加入</button>';
      } else {
        html+='<button onclick="joinGroup('+g2.groupId+')">加入小组</button>';
      }
      html+='</div></div>';
    });
    g.innerHTML=html;
  }

  // 创建
  function showCreate(){document.getElementById('createModal').style.display='flex';}
  function closeCreate(){document.getElementById('createModal').style.display='none';}
  function doCreate(){
    var name=document.getElementById('gName').value.trim();
    if(!name){showToast('请输入小组名称');return;}
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},
      body:'action=create&name='+encodeURIComponent(name)+'&description='+encodeURIComponent(document.getElementById('gDesc').value.trim())+'&maxMembers='+document.getElementById('gMax').value})
    .then(function(r){return r.json();}).then(function(d){
      showToast(d.message||'创建成功');
      if(d.code===200){closeCreate();loadGroups();}
    }).catch(function(){showToast('创建失败');});
  }

  // 加入
  function joinGroup(gid){
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=join&groupId='+gid})
    .then(function(r){return r.json();}).then(function(d){showToast(d.message||'操作成功');if(d.code===200)loadGroups();}).catch(function(){showToast('操作失败');});
  }

  // 退出
  function leaveGroup(gid){
    if(!confirm('确定退出该小组吗？'))return;
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=leave&groupId='+gid})
    .then(function(r){return r.json();}).then(function(d){showToast(d.message||'操作成功');if(d.code===200)loadGroups();}).catch(function(){showToast('操作失败');});
  }

  // 解散
  function dismissGroup(gid){
    if(!confirm('确定解散该小组吗？此操作不可撤销。'))return;
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=dismiss&groupId='+gid})
    .then(function(r){return r.json();}).then(function(d){showToast(d.message||'操作成功');if(d.code===200)loadGroups();}).catch(function(){showToast('操作失败');});
  }

  // 详情弹窗
  function showGroupDetail(gid){
    fetch('group',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=detail&groupId='+gid})
    .then(function(r){return r.json();}).then(function(d){
      if(d.code!==200){showToast(d.message||'加载失败');return;}
      var g=d.data;
      document.getElementById('detailName').textContent=g.name;
      document.getElementById('detailMeta').textContent='创建者：'+esc(g.creatorName)+' · '+g.memberCount+'/'+g.maxMembers+'人';
      document.getElementById('detailDesc').textContent=g.description||'暂无简介';
      var el=document.getElementById('detailMembers');
      if(g.members&&g.members.length){
        var html='';
        g.members.forEach(function(m){
          var col=colorFor(m.name);
          html+='<div style="display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid var(--border);">';
          html+='<div style="width:36px;height:36px;border-radius:50%;border:2px solid var(--ink);background:'+col+';display:flex;align-items:center;justify-content:center;color:var(--paper);font-weight:700;font-size:.8rem;">'+esc(m.name).charAt(0)+'</div>';
          html+='<div><div style="font-size:.88rem;font-weight:700;">'+esc(m.name)+(m.userId===g.creatorId?' <span style="font-size:.65rem;background:var(--accent);color:var(--paper);padding:1px 6px;border-radius:2px;">创建者</span>':'')+'</div>';
          html+='<div style="font-size:.72rem;color:var(--muted);">'+esc(m.department||'')+(m.grade?' · '+esc(m.grade):'')+'</div></div></div>';
        });
        el.innerHTML=html;
      } else {
        el.innerHTML='<div style="color:var(--muted);padding:12px 0;">暂无成员</div>';
      }
      document.getElementById('detailModal').style.display='flex';
    }).catch(function(){showToast('加载失败');});
  }

  loadGroups();
</script>
</body>
</html>
