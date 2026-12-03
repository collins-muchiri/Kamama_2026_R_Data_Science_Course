(() => {
  const $ = (s, root=document) => root.querySelector(s);
  const page = $("#pageContent");
  const nav = $("#courseNav");
  const params = new URLSearchParams(location.search);
  let course = null;
  let units = [];
  let currentPath = "";
  let completed = new Set();

  const esc = value => String(value ?? "").replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const slugNum = item => String(item.number ?? item.id ?? "").replace(/[^0-9]/g,"").padStart(2,"0");
  const progressKey = () => "kamama-course-progress:" + (course?.repo || "course");
  function readProgress() {
    try { completed = new Set(JSON.parse(localStorage.getItem(progressKey()) || "[]")); }
    catch { completed = new Set(); }
  }
  function saveProgress() {
    try { localStorage.setItem(progressKey(), JSON.stringify([...completed])); } catch {}
    updateProgress();
  }
  function updateProgress() {
    const total = units.length || 0;
    const done = units.filter(u => completed.has(u.path)).length;
    const pct = total ? Math.round(done / total * 100) : 0;
    $("#sidebarProgress").textContent = pct + "%";
    $("#sidebarProgressBar").style.width = pct + "%";
    $("#sidebarProgressText").textContent = done + " of " + total + " lessons completed";
  }
  const flatten = stages => (stages || []).flatMap(s => (s.modules || []).map((u,i) => ({...u,stage:s,number:u.number || i+1})));
  function rawUrl(path) {
    return "https://raw.githubusercontent.com/" + course.owner + "/" + course.repo + "/main/" + path.split("/").map(encodeURIComponent).join("/");
  }
  function githubUrl(path) {
    return "https://github.com/" + course.owner + "/" + course.repo + "/blob/main/" + path.split("/").map(encodeURIComponent).join("/");
  }
  function setUrl(path) {
    const url = new URL(location.href);
    if (path) url.searchParams.set("lesson", path); else url.searchParams.delete("lesson");
    history.pushState({path}, "", url);
  }
  function stageFor(path) { return units.find(u => u.path === path)?.stage; }
  function renderNav() {
    nav.innerHTML = (course.stages || []).map((stage,si) => {
      const items = (stage.modules || []).map((u,i) => {
        const done = completed.has(u.path);
        const active = currentPath === u.path;
        const n = u.number || (si*10+i+1);
        return '<button class="nav-item '+(active?'active':'')+'" data-path="'+esc(u.path)+'" title="'+esc(u.title)+'"><span class="unit-num">'+esc(String(n).padStart(2,"0"))+'</span><span class="unit-name">'+esc(u.title)+'</span>'+(done?'<span class="done-mark">✓</span>':'')+'</button>';
      }).join("");
      return '<div class="nav-stage"><div class="nav-stage-title">'+esc(stage.title)+'</div><div class="nav-stage-list">'+items+'</div></div>';
    }).join("");
    updateProgress();
  }
  function openSidebar(open) {
    $("#sidebar").classList.toggle("open",open);
    $("#sidebarScrim").classList.toggle("show",open);
    $("#menuToggle").setAttribute("aria-expanded",String(open));
  }
  function header(title) {
    $("#crumbCurrent").textContent = title || "Overview";
    document.title = (title ? title + " | " : "") + course.title;
  }
  function stageCard(stage,index) {
    const done = (stage.modules||[]).filter(u=>completed.has(u.path)).length;
    const count = (stage.modules||[]).length;
    const first = stage.modules?.[0];
    return '<article class="stage-card"><div class="stage-top"><span class="stage-label">STAGE '+String(index+1).padStart(2,"0")+'</span><span class="stage-period">'+esc(stage.period||"Self-paced")+'</span></div><h3>'+esc(stage.title)+'</h3><p>'+esc(stage.summary||"Build the concepts and practical skills in this part of the course.")+'</p><div class="stage-meta"><span>'+count+' lessons · '+done+' completed</span><button class="stage-open" data-path="'+esc(first?.path||"")+'">Open stage →</button></div></article>';
  }
  function renderHome() {
    currentPath = "";
    header("Overview");
    renderNav();
    const stats = (course.stats||[]).map(s=>'<div class="metric-card"><strong>'+esc(s.value)+'</strong><span>'+esc(s.label)+'</span></div>').join("");
    const tracks = (course.tracks||[]).map((t,i)=>'<div class="track-row"><span class="track-mark">'+esc(t.mark||String(i+1))+'</span><div><strong>'+esc(t.title)+'</strong><span>'+esc(t.description||"")+'</span></div></div>').join("");
    const stages = (course.stages||[]).map(stageCard).join("");
    const resources = (course.resources||[]).map((r,i)=>'<a class="resource-card" href="#" data-path="'+esc(r.path)+'"><span class="resource-number">'+String(i+1).padStart(2,"0")+'</span><strong>'+esc(r.title)+'</strong><span>'+esc(r.description||"Open course reference")+'</span></a>').join("");
    const featured = course.featured ? '<div class="featured-grid"><article class="feature-card primary-feature"><div class="section-kicker">BUILD SOMETHING REAL</div><h3>'+esc(course.featured.title)+'</h3><p>'+esc(course.featured.description)+'</p><button class="button primary" data-path="'+esc(course.featured.path)+'">Open project brief →</button></article><article class="feature-card"><div class="section-kicker">HOW TO LEARN</div><h3>Read · Practise · Explain</h3><p>'+esc(course.learningModel||"Work through the lesson, complete the practical exercise, check your results and explain the decisions behind your work.")+'</p><div class="callout">Your progress is stored locally in this browser. It is not sent to the course author or GitHub.</div></article></div>' : "";
    const first = units[0];
    const last = [...units].reverse().find(u=>completed.has(u.path));
    const startPath = last?.path || first?.path || "";
    page.innerHTML = '<section class="hero"><div class="hero-copy"><p class="eyebrow">'+esc(course.eyebrow||"OPEN COURSE · SELF-PACED")+'</p><h1>'+esc(course.heroTitle||course.title)+'</h1><p class="hero-lead">'+esc(course.description)+'</p><div class="hero-actions"><button class="button primary" data-path="'+esc(startPath)+'">'+(last?'Continue learning':'Start learning')+' <span aria-hidden="true">→</span></button><a class="button ghost" href="'+esc(course.repoUrl)+'" target="_blank" rel="noopener">Explore course files ↗</a></div></div><div class="hero-panel"><p class="panel-kicker">THE LEARNING MODEL</p><h2>'+esc(course.panelTitle||"A structured path from concepts to applied work")+'</h2>'+tracks+'<p class="panel-note">'+esc(course.panelNote||"Learn with practical examples, build evidence and keep your work reproducible.")+'</p></div></section><div class="metric-grid">'+stats+'</div><div class="section-head"><div><p class="section-kicker">THE CURRICULUM</p><h2>Your learning pathway</h2></div><p>Follow the stages in order or use search to jump to a topic. Each lesson opens the original teaching material alongside its source file.</p></div><div class="stage-grid">'+stages+'</div>'+featured+'<div class="section-head"><div><p class="section-kicker">COURSE LIBRARY</p><h2>Guides and resources</h2></div></div><div class="resource-grid">'+resources+'</div><div class="callout">Learning progress is browser-local. To keep a permanent record, also update the progress tracker in the repository or save your completed notebooks and project work to your own fork.</div>';
    $("#pageContent").focus({preventScroll:true});
  }
  function renderSearch(query) {
    const q=query.trim().toLowerCase();
    const found=units.filter(u=>(u.title+" "+(u.summary||"")+" "+(u.stage?.title||"")).toLowerCase().includes(q));
    currentPath="";
    header("Search results");
    renderNav();
    page.innerHTML='<div class="section-head"><div><p class="section-kicker">COURSE SEARCH</p><h2>Results for “'+esc(query)+'”</h2></div><p>'+found.length+' matching lessons found across the curriculum.</p></div>'+(found.length?'<div class="search-results">'+found.map(u=>'<a href="#" class="search-result" data-path="'+esc(u.path)+'"><div><strong>'+esc(u.title)+'</strong><p>'+esc(u.stage.title)+' · '+esc(u.summary||"Open lesson")+'</p></div><small>Open lesson →</small></a>').join("")+'</div>':'<div class="empty-state">No lessons match that search. Try a broader topic such as “data”, “model”, “automation” or “statistics”.</div>');
  }
  function rewriteArticleLinks(article,path) {
    const base=rawUrl(path);
    article.querySelectorAll("a[href]").forEach(a=>{
      const href=a.getAttribute("href")||"";
      if (!href || href.startsWith("#") || href.startsWith("mailto:")) return;
      try {
        let resolved;
        if (href.startsWith("/")) resolved=new URL("https://raw.githubusercontent.com/"+course.owner+"/"+course.repo+"/main"+href);
        else resolved=new URL(href,base);
        if (resolved.hostname==="raw.githubusercontent.com" && resolved.pathname.includes("/main/")) {
          const marker="/"+course.owner+"/"+course.repo+"/main/";
          const at=resolved.pathname.indexOf(marker);
          const p=at>=0?decodeURI(resolved.pathname.slice(at+marker.length)):"";
          if (p.endsWith(".md") || p.endsWith(".markdown")) a.href="./?lesson="+encodeURIComponent(p);
          else a.href="https://github.com/"+course.owner+"/"+course.repo+"/blob/main/"+p;
        } else if (resolved.hostname==="github.com" && resolved.pathname.startsWith("/"+course.owner+"/"+course.repo+"/")) {
          a.href=resolved.href;
        } else {
          a.href=resolved.href;
          a.target="_blank"; a.rel="noopener noreferrer";
        }
      } catch {}
    });
    article.querySelectorAll("img[src]").forEach(img=>{
      try { img.src=new URL(img.getAttribute("src"),base).href; img.loading="lazy"; }
      catch {}
    });
    article.querySelectorAll("pre").forEach(pre=>{
      const btn=document.createElement("button");
      btn.type="button"; btn.className="copy-code"; btn.textContent="Copy";
      btn.addEventListener("click",async()=>{
        const code=pre.querySelector("code")?.innerText||pre.innerText;
        try { await navigator.clipboard.writeText(code); btn.textContent="Copied"; setTimeout(()=>btn.textContent="Copy",1300); }
        catch { btn.textContent="Select code"; }
      });
      pre.appendChild(btn);
    });
  }
  function renderLessonShell(unit,index) {
    const isResource = unit.kind === "Reference";
    const done = !isResource && completed.has(unit.path);
    const prev = index > 0 ? units[index-1] : null;
    const next = index >= 0 ? units[index+1] : null;
    header(unit.title);
    renderNav();
    const completionControl = isResource ? "" : '<button id="completeButton" class="tool-button '+(done?'completed':'')+'">'+(done?'✓ Completed':'Mark complete')+'</button>';
    page.innerHTML='<div class="lesson-head"><div><span class="lesson-tag">'+esc(unit.stage.title)+' · '+esc(unit.kind||"Lesson")+'</span><h1>'+esc(unit.title)+'</h1><p>'+esc(unit.summary||"Read the lesson, work through the practical steps and record the evidence you produce.")+'</p></div><div class="lesson-tools">'+completionControl+'<a class="tool-button" href="'+esc(githubUrl(unit.path))+'" target="_blank" rel="noopener">Source ↗</a></div></div><div class="lesson-layout"><article id="lessonArticle" class="lesson-article"><div class="loading-state"><span class="loader"></span><p>Loading lesson content...</p></div></article><aside class="lesson-aside"><div class="aside-card"><h3>Lesson checklist</h3><p>Read the concepts, run the examples, complete the exercises and record what you learned. Do not mark a lesson complete until you can explain the key ideas.</p></div><div class="aside-card"><h3>In this course</h3><p>'+esc(unit.stage.summary||"Work through this stage before moving to the next.")+'</p></div><div class="aside-card"><h3>Useful links</h3><a href="'+esc(githubUrl(unit.path))+'" target="_blank" rel="noopener">Open source file ↗</a><a href="'+esc(course.repoUrl)+'/issues" target="_blank" rel="noopener">Ask a question ↗</a></div></aside></div><div class="lesson-bottom">'+(prev?'<button class="nav-button" data-path="'+esc(prev.path)+'"><small>← PREVIOUS LESSON</small><strong>'+esc(prev.title)+'</strong></button>':'<span></span>')+(next?'<button class="nav-button next" data-path="'+esc(next.path)+'"><small>NEXT LESSON →</small><strong>'+esc(next.title)+'</strong></button>':'')+'</div>';
    const completeButton=$("#completeButton");
    if (completeButton) completeButton.addEventListener("click",()=>{
      if(completed.has(unit.path)) completed.delete(unit.path); else completed.add(unit.path);
      saveProgress(); renderLessonShell(unit,index);
    });
  }
  async function openLesson(path,update=true) {
    const index=units.findIndex(u=>u.path===path);
    const resource=index<0?(course.resources||[]).find(r=>r.path===path):null;
    if(index<0&&!resource){renderHome();return;}
    const unit=index>=0?units[index]:{...resource,kind:"Reference",stage:{title:"Course reference",summary:"Use this document as supporting guidance for the course."}};
    currentPath=path;
    if(update) setUrl(path);
    openSidebar(false);
    renderLessonShell(unit,index);
    const article=$("#lessonArticle");
    try {
      const response=await fetch(rawUrl(path),{cache:"no-cache"});
      if(!response.ok) throw new Error("HTTP "+response.status);
      const markdown=await response.text();
      const html=window.marked?marked.parse(markdown,{gfm:true,breaks:false}):"<pre>"+esc(markdown)+"</pre>";
      article.innerHTML=window.DOMPurify?DOMPurify.sanitize(html):html;
      rewriteArticleLinks(article,path);
      const source=document.createElement("div");
      source.className="source-row";
      source.innerHTML='<span>Original course material · '+esc(path)+'</span><a href="'+esc(githubUrl(path))+'" target="_blank" rel="noopener">View on GitHub ↗</a>';
      article.appendChild(source);
    } catch(error) {
      article.innerHTML='<div class="empty-state"><h3>Lesson could not be loaded</h3><p>The portal could not retrieve this source file. Check your connection or open the original lesson directly.</p><a class="text-link" href="'+esc(githubUrl(path))+'" target="_blank" rel="noopener">Open lesson on GitHub ↗</a><p class="completion-message">'+esc(error.message)+'</p></div>';
    }
    page.focus({preventScroll:true});
  }
  function onNavigate(path) {
    if(!path){renderHome();setUrl("");return;}
    if(units.some(u=>u.path===path)){openLesson(path);return;}
    const resource=(course.resources||[]).find(r=>r.path===path);
    if(resource){openLesson(path);return;}
    window.open(githubUrl(path),"_blank","noopener");
  }
  document.addEventListener("click",e=>{
    const target=e.target.closest("[data-path]");
    if(target){e.preventDefault();onNavigate(target.dataset.path);return;}
    const action=e.target.closest("[data-action]");
    if(action?.dataset.action==="home"){renderHome();setUrl("");openSidebar(false);}
  });
  $("#menuToggle").addEventListener("click",()=>openSidebar(!$("#sidebar").classList.contains("open")));
  $("#sidebarScrim").addEventListener("click",()=>openSidebar(false));
  const search=$("#courseSearch");
  search.addEventListener("input",()=>{const q=search.value;if(q.trim().length>=2)renderSearch(q);else if(!q.trim()&&currentPath==="")renderHome();});
  search.addEventListener("keydown",e=>{if(e.key==="Escape"){search.value="";renderHome();}});
  document.addEventListener("keydown",e=>{
    if(e.key==="/" && !["INPUT","TEXTAREA"].includes(document.activeElement.tagName)){e.preventDefault();search.focus();}
    if(e.key==="Escape")openSidebar(false);
  });
  window.addEventListener("popstate",()=>{const p=new URLSearchParams(location.search).get("lesson");if(p)openLesson(p,false);else renderHome();});
  async function init(){
    try{
      const response=await fetch("course.json",{cache:"no-cache"});
      if(!response.ok)throw new Error("Course manifest unavailable");
      course=await response.json();
      course.owner=course.owner||"collins-muchiri";
      units=flatten(course.stages);
      readProgress();
      $("#brandCourse").textContent=course.shortTitle||course.title;
      $("#repoLink").href=course.repoUrl;
      $("#topRepoLink").href=course.repoUrl;
      $("#footerCourse").textContent=course.title+" · "+(course.license||"Open learning");
      renderNav();
      const path=new URLSearchParams(location.search).get("lesson");
      if(path)openLesson(path,false);else renderHome();
    }catch(error){
      page.innerHTML='<div class="empty-state"><h2>Course portal setup needed</h2><p>'+esc(error.message)+'. Make sure course.json is deployed alongside index.html.</p></div>';
    }
  }
  init();
})();