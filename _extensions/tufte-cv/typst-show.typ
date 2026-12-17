#show: cv.with(
  name: [$cv-name$],
  role: [$cv-role$],
  contacts: ($for(cv-contacts)$[$cv-contacts$],$endfor$),
$if(date)$
  date: [$date$],
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
)
