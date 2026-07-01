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
<title>登录 · StudyBuddy</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@400;600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>
  :root {
    --ink:#1a1008; --paper:#f5f0e8; --warm:#e8dcc8;
    --accent:#c84b2a; --accent2:#2a7a5c; --gold:#d4a94a;
    --muted:#8a7a6a; --card:#faf7f2; --border:#d8cfc0;
  }
  *{margin:0;padding:0;box-sizing:border-box;}
  body{
    font-family:'Noto Serif SC',serif;
    background:var(--paper); color:var(--ink);
    min-height:100vh; display:flex; flex-direction:column;
  }
  nav{
    display:flex; align-items:center; justify-content:space-between;
    padding:18px 48px; border-bottom:2px solid var(--ink);
    background:var(--paper); position:sticky; top:0; z-index:100;
  }
  .logo{font-family:'Space Mono',monospace;font-size:1.1rem;font-weight:700;letter-spacing:.05em;color:var(--ink);text-decoration:none;}
  .logo span{color:var(--accent);}

  .page{flex:1;display:flex;align-items:center;justify-content:center;padding:60px 24px;}
  .card{
    background:var(--card); border:2px solid var(--ink);
    box-shadow:8px 8px 0 var(--ink);
    width:100%; max-width:420px; padding:48px 40px 40px;
    animation:fadeUp .35s ease;
  }
  @keyframes fadeUp{from{opacity:0;transform:translateY(16px)}to{opacity:1;transform:none}}
  .card-head{text-align:center;margin-bottom:36px;}
  .card-head .eyebrow{
    font-family:'Space Mono',monospace; font-size:.7rem;
    letter-spacing:.15em; text-transform:uppercase;
    color:var(--accent); margin-bottom:12px;
    display:flex; align-items:center; justify-content:center; gap:8px;
  }
  .card-head .eyebrow::before,.card-head .eyebrow::after{content:'';display:inline-block;width:24px;height:2px;background:var(--accent);}
  .card-head h1{font-size:1.6rem;font-weight:700;letter-spacing:-.02em;margin-bottom:6px;}
  .card-head p{font-size:.85rem;color:var(--muted);}

  .demo-box{
    border:1.5px solid var(--border); background:var(--warm);
    padding:10px 14px; font-size:.78rem; color:var(--muted);
    margin-bottom:24px; line-height:1.7;
    font-family:'Space Mono',monospace;
  }
  .demo-box strong{color:var(--ink);}

  .form-group{margin-bottom:20px;}
  .form-group label{display:block;font-size:.8rem;font-weight:700;letter-spacing:.06em;margin-bottom:8px;}
  .form-group input{
    width:100%; padding:11px 14px;
    border:2px solid var(--ink); background:var(--paper);
    font-family:'Noto Serif SC',serif; font-size:.9rem; color:var(--ink);
    outline:none; transition:border-color .2s,box-shadow .2s;
    border-radius:2px;
  }
  .form-group input:focus{border-color:var(--accent);box-shadow:3px 3px 0 var(--accent);}
  .error-tip{font-size:.75rem;color:var(--accent);margin-top:5px;display:none;}
  .error-tip.show{display:block;}
  .alert-box{
    border:2px solid var(--accent); background:#fdf0ec;
    padding:10px 14px; font-size:.85rem; color:var(--accent);
    margin-bottom:18px; display:none;
  }
  .alert-box.show{display:block;}

  .btn-primary{
    width:100%; padding:13px;
    background:var(--ink); color:var(--paper);
    border:2px solid var(--ink); font-family:'Noto Serif SC',serif;
    font-size:1rem; font-weight:700; cursor:pointer;
    transition:background .2s,color .2s; border-radius:2px;
    letter-spacing:.04em;
  }
  .btn-primary:hover{background:var(--accent);border-color:var(--accent);}
  .btn-primary.loading{opacity:.6;pointer-events:none;}

  .divider{display:flex;align-items:center;gap:12px;margin:20px 0;color:var(--muted);font-size:.78rem;font-family:'Space Mono',monospace;}
  .divider::before,.divider::after{content:'';flex:1;height:1px;background:var(--border);}

  .footer-links{text-align:center;font-size:.85rem;color:var(--muted);}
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
      <div class="eyebrow">登录账号</div>
      <h1>欢迎回来</h1>
      <p>找到你的学习搭子，一起进步</p>
    </div>

    <div class="demo-box">
      <strong>测试账号：</strong>2021001001 / 2021001002 / 2021001003<br>
      <strong>密码：</strong>123456
    </div>

    <div class="alert-box" id="alertBox"></div>

    <form id="loginForm" novalidate>
      <div class="form-group">
        <label>学号</label>
        <input type="text" id="username" placeholder="请输入学号" autocomplete="username">
        <div class="error-tip" id="usernameErr">请输入学号</div>
      </div>
      <div class="form-group">
        <label>密码</label>
        <input type="password" id="password" placeholder="请输入密码" autocomplete="current-password">
        <div class="error-tip" id="passwordErr">请输入密码</div>
      </div>
      <button type="submit" class="btn-primary" id="loginBtn">登 录</button>
    </form>

    <div class="divider">or</div>
    <div class="footer-links">还没有账号？<a href="register.jsp">立即注册 →</a></div>
  </div>
</div>

<script>
  var form=document.getElementById('loginForm'),btn=document.getElementById('loginBtn'),ab=document.getElementById('alertBox');
  function showAlert(m){ab.textContent=m;ab.classList.add('show');}
  function hideAlert(){ab.classList.remove('show');}
  form.addEventListener('submit',function(e){
    e.preventDefault();hideAlert();
    var u=document.getElementById('username').value.trim(),p=document.getElementById('password').value,ok=true;
    if(!u){document.getElementById('usernameErr').classList.add('show');ok=false;}else{document.getElementById('usernameErr').classList.remove('show');}
    if(!p){document.getElementById('passwordErr').classList.add('show');ok=false;}else{document.getElementById('passwordErr').classList.remove('show');}
    if(!ok)return;
    btn.textContent='登录中…';btn.classList.add('loading');
    fetch('user',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'action=login&username='+encodeURIComponent(u)+'&password='+encodeURIComponent(p)})
    .then(function(r){return r.json();})
    .then(function(d){
      if(d.code===200){btn.textContent='✓ 成功，跳转中…';setTimeout(function(){window.location.href='index.jsp';},600);}
      else{showAlert(d.message||'用户名或密码错误');btn.textContent='登 录';btn.classList.remove('loading');}
    })
    .catch(function(){showAlert('网络请求失败');btn.textContent='登 录';btn.classList.remove('loading');});
  });
</script>
</body>
</html>
