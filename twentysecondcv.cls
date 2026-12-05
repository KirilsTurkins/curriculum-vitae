% Original authors: Carmine Spagnuolo (cspagnuolo@unisa.it),
% Vel (vel@LaTeXTemplates.com), Harsh (harsh.gadgil@gmail.com),
% and Zabuzard (zabuza.dev@gmail.com).
% Adapted layout distributed under GPL-3.0. See LICENSE and NOTICE.md.
% Modified 2026-12-05 to add the AutoDealRadar sidebar link.
% Changes: A4, portable fonts, two curated sidebars, readable skill groups,
% flexible timeline entries, restrained colours, and page footers.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{twentysecondcv}[2026/10/22 Adapted Twenty Seconds CV]
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass{article}

\RequirePackage[quiet]{fontspec}
\RequirePackage[sfdefault]{ClearSans}
\RequirePackage{tikz}
\RequirePackage{xcolor}
\RequirePackage[absolute,overlay]{textpos}
\RequirePackage{ragged2e}
\RequirePackage{etoolbox}
\RequirePackage{enumitem}
\RequirePackage{graphicx}
\RequirePackage{fontawesome}
\RequirePackage{parskip}
\RequirePackage[a4paper,left=7.25cm,right=1.2cm,top=1.15cm,bottom=1.45cm,nohead,nofoot]{geometry}
\RequirePackage[unicode,hidelinks]{hyperref}

\definecolor{pblue}{HTML}{146C94}
\definecolor{gray}{HTML}{303A43}
\definecolor{lightgray}{HTML}{64737D}
\definecolor{sidecolor}{HTML}{EDF2F5}
\definecolor{rulecolor}{HTML}{CAD7DF}
\color{gray}
\pagestyle{empty}
\setlength{\parindent}{0pt}
\setlength{\parskip}{4pt}
\setlength{\TPHorizModule}{1cm}
\setlength{\TPVertModule}{1cm}
\setlength{\emergencystretch}{1.5em}
\setlist[itemize]{leftmargin=1.05em,itemsep=3pt,topsep=4pt,parsep=0pt,label=\textcolor{pblue}{\small\textbullet}}
\urlstyle{same}
\newcommand{\headingfont}{\sffamily\bfseries}

% Personal data is supplied in cv.tex.
\newcommand{\cvname}[1]{\def\@cvname{#1}}
\newcommand{\cvjobtitle}[1]{\def\@cvjobtitle{#1}}
\newcommand{\cvavatar}[1]{\def\@cvavatar{#1}}
\newcommand{\cvaddress}[1]{\def\@cvaddress{#1}}
\newcommand{\cvmail}[1]{\def\@cvmail{#1}}
\newcommand{\cvlinkedin}[1]{\def\@cvlinkedin{#1}}
\newcommand{\cvgithub}[1]{\def\@cvgithub{#1}}
\newcommand{\cvsite}[1]{\def\@cvsite{#1}}
\newcommand{\cvproductsite}[1]{\def\@cvproductsite{#1}}

% The shaded sidebar and blue section accents follow the upstream template.
\newcommand{\sidebarbackground}{%
  \begin{tikzpicture}[remember picture,overlay]
    \fill[sidecolor] (current page.north west) rectangle
      ([xshift=6.55cm]current page.south west);
    \fill[pblue] (current page.north west) rectangle
      ([xshift=6.55cm,yshift=-0.12cm]current page.north west);
    \node[anchor=south east,text=lightgray,font=\scriptsize]
      at ([xshift=-1.2cm,yshift=0.55cm]current page.south east)
      {Kirils Turkins\quad /\quad \thepage};
  \end{tikzpicture}%
}
\newcommand{\profilesection}[1]{%
  \par\vspace{10pt}{\large\headingfont\color{pblue}#1}\par
  \vspace{-2pt}{\color{rulecolor}\rule{\linewidth}{0.5pt}}\par\vspace{3pt}%
}
\newcommand{\skillgroup}[2]{%
  {\bfseries #1}\par\vspace{-2pt}#2\par\vspace{5pt}%
}
\newcommand{\contactline}[2]{%
  \par\noindent\makebox[0.55cm][l]{\color{pblue}#1}%
  \parbox[t]{4.7cm}{#2}\par\vspace{4pt}%
}
\newcommand{\sidebaridentity}{%
  {\fontsize{25}{27}\selectfont\headingfont\color{pblue}\@cvname}\par
  \vspace{5pt}{\fontsize{12}{15}\selectfont\@cvjobtitle}\par
}
\newsavebox{\sidebarbox}
\newenvironment{sidebar}{%
  \sidebarbackground
  \begin{lrbox}{\sidebarbox}\begin{minipage}[t]{5.25cm}
  \RaggedRight\fontsize{9.5}{12.4}\selectfont
}{%
  \end{minipage}\end{lrbox}%
  \ifdim\dimexpr\ht\sidebarbox+\dp\sidebarbox\relax>26.8cm
    \ClassError{twentysecondcv}{Sidebar exceeds available page height}{Shorten the sidebar content.}%
  \fi
  \begin{textblock}{5.25}(0.65,1.15)\usebox{\sidebarbox}\end{textblock}%
}
\newcommand{\makesidebarFirst}{%
  \begin{sidebar}
    \sidebaridentity
    \vspace{12pt}
    {\centering\includegraphics[width=3.65cm]{\@cvavatar}\par}
    \vspace{12pt}
    \contactline{\faMapMarker}{\@cvaddress}
    \contactline{\faEnvelopeO}{\href{mailto:\@cvmail}{\@cvmail}}
    \contactline{\faLinkedin}{\href{https://www.linkedin.com/in/\@cvlinkedin/}{linkedin.com/in/\@cvlinkedin}}
    \contactline{\faGithub}{\href{https://github.com/\@cvgithub}{github.com/\@cvgithub}}
    \contactline{\faGlobe}{\href{https://\@cvsite/}{\@cvsite}}
    \contactline{\faGlobe}{\href{https://\@cvproductsite/}{\@cvproductsite}}
    \profilesection{Core technologies}
    \skillgroup{Backend}{Java 21/25, Spring Boot 3/4,\\REST, WebSocket/STOMP,\\Spring Security, JWT, OpenAPI}
    \skillgroup{Data \& testing}{SQL, PostgreSQL, Liquibase,\\automated tests, Playwright}
    \skillgroup{Cloud \& delivery}{Azure, Kubernetes, Terraform,\\Docker, Linux, Nginx, Cloudflare,\\GitLab CI/CD, GitHub Actions}
    \skillgroup{Frontend \& interactive}{Angular, TypeScript, C\#, Unity 6}
    \skillgroup{Product integrations}{OpenAI API integration,\\Stripe, Brevo (AutoDealRadar)}
    \profilesection{Languages}
    \begin{tabular*}{\linewidth}{@{\extracolsep{\fill}}ll}
      German & C1\\
      English & C1\\
      Russian & B1\\
      Spanish & A2
    \end{tabular*}
  \end{sidebar}%
}
\newcommand{\makesidebarSecond}{%
  \begin{sidebar}
    {\fontsize{19}{22}\selectfont\headingfont\color{pblue}\@cvname}\par
    \vspace{3pt}Selected engineering work\par
    \profilesection{Additional technologies}
    \skillgroup{Systems \& native}{Rust, WebAssembly, Tauri}
    \skillgroup{Embedded \& automation}{C++, ESP32, PlatformIO,\\camera integration, image processing, PowerShell}
    \skillgroup{Game development}{URP 2D, Addressables,\\Shader Graph, editor tools}
    \profilesection{Selected training}
    \training{Oct 2025}{Hibernate: Advanced Development Techniques}{}
    \training{Aug 2025}{DORA: Digital Operational Resilience Act in the Finance Sector}{adesso SE}
  \end{sidebar}%
}
\newcommand{\training}[3]{%
  {\color{lightgray}\scriptsize #1}\par\vspace{-2pt}
  {\bfseries #2}\ifblank{#3}{}{\par #3}\par\vspace{7pt}%
}

% Preserve the template's first-three-letter section accent.
\def\@sectioncolor#1#2#3{{\color{pblue}#1#2#3}}
\renewcommand{\section}[1]{%
  \par\addvspace{12pt}{\fontsize{19}{22}\selectfont\headingfont\@sectioncolor #1}\par
  \vspace{3pt}%
}
\newcommand{\entry}[4]{%
  \par\addvspace{9pt}
  {\bfseries\fontsize{11.3}{14}\selectfont #1}\par\vspace{1pt}
  {\color{pblue}\bfseries #2}\par
  {\small\color{lightgray}#3}\par\vspace{2pt}
  #4\par
}
\newcommand{\project}[4]{%
  \entry{#1}{#2}{#3}{#4}%
}
\newcommand{\projectfocus}[2]{\textbf{#1}\quad #2\par\vspace{4pt}}
\newcommand{\techline}[1]{\par\vspace{3pt}{\small\color{lightgray}#1}\par}

