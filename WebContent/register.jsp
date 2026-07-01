<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campus.studybuddy.model.User" %>
<%
    User me = (User) session.getAttribute("user");
    if (me != null) { response.sendRedirect("index.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>注册 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root{--ink:#1a1008;--paper:#f5f0e8;--warm:#e8dcc8;--accent:#c84b2a;--accent2:#2a7a5c;--gold:#d4a94a;--muted:#8a7a6a;--card:#faf7f2;--border:#d8cfc0;}
  *{margin:0;padding:0;box-sizing:border-box;}
  body{font-family:'Noto Serif SC',serif;background:var(--paper);color:var(--ink);min-height:100vh;display:flex;flex-direction:column;}
  nav{display:flex;align-items:center;justify-content:space-between;padding:18px 48px;border-bottom:2px solid var(--ink);background:var(--paper);position:sticky;top:0;z-index:100;}
  .logo{font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;letter-spacing:.05em;color:var(--ink);text-decoration:none;}
  .logo span{color:var(--accent);}
  .page{flex:1;display:flex;align-items:flex-start;justify-content:center;padding:48px 24px;}
  .card{background:var(--card);border:2px solid var(--ink);box-shadow:8px 8px 0 var(--ink);width:100%;max-width:560px;padding:44px 40px 36px;animation:fadeUp .35s ease;}
  @keyframes fadeUp{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:none}}
  .card-head{text-align:center;margin-bottom:32px;}
  .eyebrow{font-family:'Space Mono',monospace;font-size:.7rem;letter-spacing:.15em;text-transform:uppercase;color:var(--accent);margin-bottom:10px;display:flex;align-items:center;justify-content:center;gap:8px;}
  .eyebrow::before,.eyebrow::after{content:'';display:inline-block;width:24px;height:2px;background:var(--accent);}
  .card-head h1{font-size:1.5rem;font-weight:700;letter-spacing:-.02em;margin-bottom:4px;}
  .card-head p{font-size:.85rem;color:var(--muted);}

  .section-sep{display:flex;align-items:center;gap:12px;margin:24px 0 14px;font-family:'Space Mono',monospace;font-size:.68rem;letter-spacing:.12em;text-transform:uppercase;color:var(--muted);}
  .section-sep::before,.section-sep::after{content:'';flex:1;height:1px;background:var(--border);}

  .form-row{display:grid;grid-template-columns:1fr 1fr;gap:16px;}
  .form-group{margin-bottom:16px;}
  .form-group label{display:block;font-size:.8rem;font-weight:700;letter-spacing:.06em;margin-bottom:7px;}
  .form-group input,.form-group select,.form-group textarea{
    width:100%;padding:10px 13px;border:2px solid var(--ink);background:var(--paper);
    font-family:'Noto Serif SC',serif;font-size:.88rem;color:var(--ink);
    outline:none;transition:border-color .2s,box-shadow .2s;border-radius:2px;
  }
  .form-group input:focus,.form-group select:focus,.form-group textarea:focus{border-color:var(--accent);box-shadow:3px 3px 0 var(--accent);}
  .form-group textarea{resize:vertical;min-height:72px;}
  .error-tip{font-size:.75rem;color:var(--accent);margin-top:4px;display:none;}
  .error-tip.show{display:block;}

  .tag-grid{display:flex;flex-wrap:wrap;gap:8px;}
  .tag-item input[type=checkbox]{display:none;}
  .tag-item label{
    font-family:'Space Mono',monospace;font-size:.72rem;padding:5px 13px;
    border:1.5px solid var(--ink);cursor:pointer;transition:all .15s;
    user-select:none;background:var(--paper);color:var(--ink);border-radius:2px;
  }
  .tag-item input:checked+label{background:var(--accent2);color:var(--paper);border-color:var(--accent2);}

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
  .footer-links{text-align:center;font-size:.85rem;color:var(--muted);margin-top:18px;}
  .footer-links a{color:var(--accent);text-decoration:none;font-weight:700;}
  .footer-links a:hover{text-decoration:underline;}
</style>
</head>
<body>
<nav>
  <a href="index.jsp" class="logo">Study<span>Buddy</span></a>
</nav>
<div class="page">
  <div class="card">
    <div class="card-head">
      <div class="eyebrow">创建账号</div>
      <h1>加入学习搭子</h1>
      <p>填写信息，找到志同道合的伙伴</p>
    </div>

    <div class="alert-box" id="alertBox"></div>

    <form id="registerForm" novalidate>
      <div class="section-sep">基本信息</div>
      <div class="form-row">
        <div class="form-group">
          <label>学号 *</label>
          <input type="text" id="username" placeholder="如 2021001001">
          <div class="error-tip" id="usernameErr">请输入学号</div>
        </div>
        <div class="form-group">
          <label>姓名 *</label>
          <input type="text" id="name" placeholder="真实姓名">
          <div class="error-tip" id="nameErr">请输入姓名</div>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>院系</label>
          <select id="department">
            <option value="">请选择院系</option>
            <option>计算机学院</option><option>软件工程学院</option>
            <option>数学学院</option><option>英语学院</option>
            <option>物理学院</option><option>经济学院</option>
            <option>信息安全学院</option><option>人工智能学院</option>
            <option>其他</option>
          </select>
        </div>
        <div class="form-group">
          <label>年级</label>
          <select id="grade">
            <option value="">请选择年级</option>
            <option>大一</option><option>大二</option>
            <option>大三</option><option>大四</option>
            <option>研一</option><option>研二</option><option>研三</option>
          </select>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>性别</label>
          <select id="gender"><option value="">不填写</option><option value="男">男</option><option value="女">女</option></select>
        </div>
        <div class="form-group">
          <label>手机号</label>
          <input type="text" id="phone" placeholder="选填">
        </div>
      </div>

      <div class="section-sep">学科兴趣</div>
      <div class="tag-grid" id="tagGrid">
        <div class="tag-item"><input type="checkbox" id="t1" value="Java"><label for="t1">Java</label></div>
        <div class="tag-item"><input type="checkbox" id="t2" value="Python"><label for="t2">Python</label></div>
        <div class="tag-item"><input type="checkbox" id="t3" value="算法"><label for="t3">算法</label></div>
        <div class="tag-item"><input type="checkbox" id="t4" value="数据结构"><label for="t4">数据结构</label></div>
        <div class="tag-item"><input type="checkbox" id="t5" value="机器学习"><label for="t5">机器学习</label></div>
        <div class="tag-item"><input type="checkbox" id="t6" value="数学"><label for="t6">数学</label></div>
        <div class="tag-item"><input type="checkbox" id="t7" value="英语"><label for="t7">英语</label></div>
        <div class="tag-item"><input type="checkbox" id="t8" value="物理"><label for="t8">物理</label></div>
        <div class="tag-item"><input type="checkbox" id="t9" value="竞赛"><label for="t9">竞赛</label></div>
        <div class="tag-item"><input type="checkbox" id="t10" value="考研"><label for="t10">考研</label></div>
      </div>
      <input type="hidden" id="subjectTags">

      <div class="form-group" style="margin-top:16px;">
        <label>学习偏好</label>
        <textarea id="studyPreference" placeholder="介绍你的学习习惯，如：喜欢在图书馆安静学习，偏好早上…"></textarea>
      </div>

      <div class="section-sep">设置密码</div>
      <div class="form-row">
        <div class="form-group">
          <label>密码 *</label>
          <input type="password" id="password" placeholder="至少 6 位">
          <div class="error-tip" id="passwordErr">密码至少 6 位</div>
        </div>
        <div class="form-group">
          <label>确认密码 *</label>
          <input type="password" id="confirmPassword" placeholder="再输一次">
          <div class="error-tip" id="confirmErr">两次密码不一致</div>
        </div>
      </div>

      <button type="submit" class="btn-primary" id="regBtn">注 册</button>
    </form>
    <div class="footer-links">已有账号？<a href="login.jsp">立即登录 →</a></div>
  </div>
</div>
<script>
  document.getElementById('tagGrid').addEventListener('change',function(){
    document.getElementById('subjectTags').value=Array.from(document.querySelectorAll('#tagGrid input:checked')).map(function(e){return e.value;}).join(',');
  });
  var ab=document.getElementById('alertBox');
  function showAlert(m){ab.textContent=m;ab.classList.add('show');}
  function hideAlert(){ab.classList.remove('show');}
  document.getElementById('registerForm').addEventListener('submit',function(e){
    e.preventDefault();hideAlert();
    var u=document.getElementById('username').value.trim(),n=document.getElementById('name').value.trim(),p=document.getElementById('password').value,c=document.getElementById('confirmPassword').value,ok=true;
    if(!u){document.getElementById('usernameErr').classList.add('show');ok=false;}else{document.getElementById('usernameErr').classList.remove('show');}
    if(!n){document.getElementById('nameErr').classList.add('show');ok=false;}else{document.getElementById('nameErr').classList.remove('show');}
    if(p.length<6){document.getElementById('passwordErr').classList.add('show');ok=false;}else{document.getElementById('passwordErr').classList.remove('show');}
    if(p!==c){document.getElementById('confirmErr').classList.add('show');ok=false;}else{document.getElementById('confirmErr').classList.remove('show');}
    if(!ok)return;
    var btn=document.getElementById('regBtn');btn.textContent='注册中…';btn.classList.add('loading');
    fetch('user',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:new URLSearchParams({action:'register',username:u,password:p,name:n,gender:document.getElementById('gender').value,phone:document.getElementById('phone').value.trim(),department:document.getElementById('department').value,grade:document.getElementById('grade').value,subjectTags:document.getElementById('subjectTags').value,studyPreference:document.getElementById('studyPreference').value.trim()}).toString()})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code===200){btn.textContent='✓ 注册成功，跳转中…';setTimeout(function(){window.location.href='login.jsp';},800);}
      else{showAlert(d.message||'注册失败');btn.textContent='注 册';btn.classList.remove('loading');}
    })
    .catch(function(){showAlert('网络请求失败');btn.textContent='注 册';btn.classList.remove('loading');});
  });
</script>
</body>
</html>
