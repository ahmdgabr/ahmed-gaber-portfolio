/* Navigation, accessibility, filtering, theme, and contact form */
const toggle=document.querySelector(".menu-toggle");
const links=document.querySelector(".nav-links");
if(toggle&&links){
  toggle.addEventListener("click",()=>{
    const open=links.classList.toggle("open");
    toggle.setAttribute("aria-expanded",String(open));
    toggle.setAttribute("aria-label",open?"Close navigation":"Open navigation");
  });
  links.querySelectorAll("a").forEach(link=>link.addEventListener("click",()=>{
    links.classList.remove("open");
    toggle.setAttribute("aria-expanded","false");
    toggle.setAttribute("aria-label","Open navigation");
  }));
}
const year=document.getElementById("year");
if(year)year.textContent=new Date().getFullYear();

/* Project filters */
const filterButtons=[...document.querySelectorAll(".filter-button")];
const projectCards=[...document.querySelectorAll(".project-card[data-tools]")];
filterButtons.forEach(button=>button.addEventListener("click",()=>{
  const filter=button.dataset.filter;
  filterButtons.forEach(item=>{
    const active=item===button;
    item.classList.toggle("is-active",active);
    item.setAttribute("aria-pressed",String(active));
  });
  projectCards.forEach(card=>{
    const tools=card.dataset.tools.split(/[\s,]+/).map(tool=>tool.trim().toLowerCase()).filter(Boolean);
    const visible=filter==="all"||tools.includes(filter.toLowerCase());
    card.classList.toggle("is-hidden",!visible);
  });
}));

/* Persistent theme preference; defaults to the operating-system setting */
const themeButton=document.querySelector(".theme-toggle");
const storedTheme=(()=>{try{return localStorage.getItem("portfolio-theme")}catch(error){return null}})();
const prefersDark=window.matchMedia&&window.matchMedia("(prefers-color-scheme: dark)").matches;
function applyTheme(theme){
  document.body.classList.toggle("theme-dark",theme==="dark");
  if(themeButton){
    themeButton.setAttribute("aria-label",theme==="dark"?"Switch to light theme":"Switch to dark theme");
    themeButton.setAttribute("aria-pressed",String(theme==="dark"));
  }
}
applyTheme(storedTheme||(prefersDark?"dark":"light"));
if(themeButton)themeButton.addEventListener("click",()=>{
  const next=document.body.classList.contains("theme-dark")?"light":"dark";
  applyTheme(next);
  try{localStorage.setItem("portfolio-theme",next)}catch(error){}
});

/* Reveal content when it enters the viewport, unless reduced motion is requested */
const reduceMotion=window.matchMedia("(prefers-reduced-motion: reduce)").matches;
if(!reduceMotion&&"IntersectionObserver"in window){
  const selectors=[".hero-copy > *",".hero-card",".trust-inner > *",".section-heading > *",".project-card",".skill-row",".about-section > *",".contact-inner > *"];
  selectors.forEach(selector=>document.querySelectorAll(selector).forEach((element,index)=>{
    element.classList.add("scroll-reveal");
    element.style.setProperty("--reveal-delay",Math.min(index*75,350)+"ms");
  }));
  const observer=new IntersectionObserver((entries,currentObserver)=>{
    entries.forEach(entry=>{
      if(entry.isIntersecting){entry.target.classList.add("is-visible");currentObserver.unobserve(entry.target)}
    });
  },{threshold:.12,rootMargin:"0px 0px -35px 0px"});
  document.querySelectorAll(".scroll-reveal").forEach(element=>observer.observe(element));
  window.addEventListener("load",()=>document.querySelectorAll(".hero-copy .scroll-reveal,.hero-card.scroll-reveal").forEach(element=>element.classList.add("is-visible")),{once:true});
}

/* Copy email */
const copyButton=document.querySelector(".copy-email");
if(copyButton)copyButton.addEventListener("click",async()=>{
  const email=copyButton.dataset.copyEmail;
  const original=copyButton.textContent;
  try{
    await navigator.clipboard.writeText(email);
    copyButton.textContent="Email copied";
  }catch(error){
    copyButton.textContent=email;
  }
  window.setTimeout(()=>{copyButton.textContent=original},2200);
});

/* Formspree endpoint must be replaced with the user's own form ID */
const form=document.getElementById("contact-form");
if(form){
  const status=document.getElementById("form-status");
  const submit=form.querySelector('button[type="submit"]');
  const endpoint=form.getAttribute("action")||"";
  const configured=!endpoint.includes("YOUR_FORM_ID");
  if(!configured){
    form.addEventListener("submit",event=>{
      event.preventDefault();
      status.textContent="The contact form is not active yet. Please use the email link until the Formspree form ID is configured.";
    });
  }else{
    form.addEventListener("submit",async event=>{
      event.preventDefault();
      if(!form.reportValidity())return;
      submit.disabled=true;submit.textContent="Sending…";status.textContent="Sending your message…";
      try{
        const response=await fetch(endpoint,{method:"POST",body:new FormData(form),headers:{Accept:"application/json"}});
        if(!response.ok)throw new Error("Request failed");
        form.reset();status.textContent="Thank you. Your message has been sent.";
      }catch(error){status.textContent="Message could not be sent. Please email me directly."}
      finally{submit.disabled=false;submit.innerHTML='Send message <span aria-hidden="true">↗</span>'}
    });
  }
}
