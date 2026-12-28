const translations = {
fr:{
nav_game:"Le jeu",nav_features:"Fonctionnalités",nav_world:"Univers",nav_roadmap:"Développement",
eyebrow:"UN JEU SANDBOX VOXEL INDÉPENDANT",
hero_title:"Imagine.<br><span>Construis.</span><br>Colorie.",
hero_lead:"Un monde fait de blocs, de possibilités et de couleurs. Bienvenue dans BlockColor, un projet de jeu indépendant imaginé autour de la liberté de construire.",
discover:"Découvrir le projet",source_code:"Code source",hero_note:"Créé indépendamment · En développement",scroll:"FAITES DÉFILER POUR EXPLORER",
section_about:"À PROPOS DU PROJET",intro_title:"Un terrain de jeu.<br><em>Huit couleurs.</em><br>Des idées sans limites.",
intro_p1:"BlockColor est un projet de jeu sandbox en voxel. Son idée centrale est simple : proposer un univers où les blocs, leurs formes et une palette de huit couleurs deviennent les outils d'une créativité libre.",
intro_p2:"Le projet a commencé dans l'écosystème Luanti. Il est présenté ici dans son état actuel, tandis qu'une réflexion autour d'une version indépendante avec son propre moteur constitue une piste d'évolution.",
follow_github:"Suivre le projet sur GitHub",section_features:"L'ESPRIT BLOCKCOLOR",features_title:"Simple à prendre en main.<br><em>Libre à imaginer.</em>",features_lead:"Les fondations d'une expérience créative, accessible et colorée.",
f1_title:"Construire en voxel",f1_text:"Assembler des blocs et des formes pour façonner des espaces qui vous ressemblent.",f2_title:"Huit couleurs",f2_text:"Une palette claire et reconnaissable au cœur de l'identité visuelle du projet.",f3_title:"Explorer et créer",f3_text:"Imaginer des paysages, des constructions et des petits mondes à habiter.",f4_title:"Un projet évolutif",f4_text:"Un développement indépendant, partagé ouvertement et amené à grandir étape par étape.",
section_world:"UN MONDE À IMAGINER",world_title:"La créativité<br>n'a pas de <em>mode d'emploi.</em>",world_text:"Des constructions aux paysages, BlockColor place l'imagination au centre. L'ambition est de faire évoluer cet univers avec une direction artistique douce, lisible et pleine de personnalité.",world_caption:"Un monde à façonner, bloc après bloc.",
section_progress:"LE PROJET AVANCE",roadmap_title:"Chaque bloc compte.<br><em>Chaque étape aussi.</em>",roadmap_lead:"BlockColor est en développement. Cette page présente les grandes directions du projet sans annoncer de fonctionnalités ou de dates qui ne sont pas encore confirmées.",
r1_title:"Prototype et identité",r1_text:"Explorer les mécaniques de blocs, les couleurs et les bases de l'expérience.",r1_state:"EN COURS / EXPLORÉ",r2_title:"Consolider le gameplay",r2_text:"Améliorer la construction, les interactions et la cohérence du monde.",r2_state:"À EXPLORER",r3_title:"Évolution indépendante",r3_text:"Étudier une version autonome et son architecture technique.",r3_state:"PISTE FUTURE",
section_join:"SUIVRE L'AVENTURE",cta_title:"Le prochain bloc<br>est entre <em>vos mains.</em>",cta_text:"Retrouvez le code, les évolutions et les informations du projet sur GitHub.",visit_repo:"Visiter le dépôt GitHub",footer_line:"Un projet indépendant imaginé avec créativité.",back_top:"Retour en haut ↑",footer_rights:"Projet indépendant"
},
en:{
nav_game:"The game",nav_features:"Features",nav_world:"The world",nav_roadmap:"Development",
eyebrow:"AN INDEPENDENT VOXEL SANDBOX GAME",
hero_title:"Imagine.<br><span>Build.</span><br>Color.",
hero_lead:"A world made of blocks, possibilities and color. Welcome to BlockColor, an independent game project built around the freedom to create.",
discover:"Explore the project",source_code:"Source code",hero_note:"Independently created · In development",scroll:"SCROLL TO EXPLORE",
section_about:"ABOUT THE PROJECT",intro_title:"A playground.<br><em>Eight colors.</em><br>Ideas without limits.",
intro_p1:"BlockColor is a voxel sandbox game project. Its central idea is simple: create a world where blocks, their shapes and a palette of eight colors become the tools for free creativity.",
intro_p2:"The project began in the Luanti ecosystem. This website presents it as it currently stands, while an independent version with its own engine is being considered as a possible next step.",
follow_github:"Follow the project on GitHub",section_features:"THE BLOCKCOLOR SPIRIT",features_title:"Easy to pick up.<br><em>Free to imagine.</em>",features_lead:"The foundations of a creative, welcoming and colorful experience.",
f1_title:"Voxel building",f1_text:"Combine blocks and shapes to create spaces that feel like your own.",f2_title:"Eight colors",f2_text:"A clear, recognizable palette at the heart of the project's visual identity.",f3_title:"Explore and create",f3_text:"Imagine landscapes, constructions and little worlds to make your own.",f4_title:"An evolving project",f4_text:"Independently developed, openly shared and growing one step at a time.",
section_world:"A WORLD TO IMAGINE",world_title:"Creativity<br>doesn't come with <em>instructions.</em>",world_text:"From constructions to landscapes, BlockColor puts imagination first. The goal is to grow this universe with a soft, readable art direction full of personality.",world_caption:"A world to shape, one block at a time.",
section_progress:"THE PROJECT IS GROWING",roadmap_title:"Every block matters.<br><em>So does every step.</em>",roadmap_lead:"BlockColor is in development. This page outlines the project's broad directions without announcing unconfirmed features or dates.",
r1_title:"Prototype and identity",r1_text:"Explore block mechanics, colors and the foundations of the experience.",r1_state:"ONGOING / EXPLORED",r2_title:"Refine the gameplay",r2_text:"Improve building, interactions and world consistency.",r2_state:"TO EXPLORE",r3_title:"Independent evolution",r3_text:"Explore a standalone version and its technical architecture.",r3_state:"FUTURE DIRECTION",
section_join:"FOLLOW THE JOURNEY",cta_title:"The next block<br>is in <em>your hands.</em>",cta_text:"Find the code, updates and project information on GitHub.",visit_repo:"Visit the GitHub repository",footer_line:"An independent project built with creativity.",back_top:"Back to top ↑",footer_rights:"Independent project"
}};
let language="fr";
function setLanguage(next){language=next;document.documentElement.lang=next;document.querySelectorAll("[data-i18n]").forEach(el=>{const key=el.dataset.i18n;if(translations[next][key])el.textContent=translations[next][key]});document.querySelectorAll("[data-i18n-html]").forEach(el=>{const key=el.dataset.i18nHtml;if(translations[next][key])el.innerHTML=translations[next][key]});document.getElementById("langToggle").textContent=next==="fr"?"EN":"FR";localStorage.setItem("blockcolor-language",next)}
document.getElementById("langToggle").addEventListener("click",()=>setLanguage(language==="fr"?"en":"fr"));
const saved=localStorage.getItem("blockcolor-language");if(saved==="en")setLanguage("en");
document.getElementById("year").textContent=new Date().getFullYear();
const menu=document.getElementById("nav"),toggle=document.getElementById("menuToggle");
toggle.addEventListener("click",()=>{const open=menu.classList.toggle("open");toggle.setAttribute("aria-expanded",String(open));toggle.textContent=open?"✕":"☰"});
menu.querySelectorAll("a").forEach(a=>a.addEventListener("click",()=>{menu.classList.remove("open");toggle.setAttribute("aria-expanded","false");toggle.textContent="☰"}));
