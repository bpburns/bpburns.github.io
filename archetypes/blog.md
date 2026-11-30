---
title: "{{ title (replace (replaceRE `^\d+-` "" .File.ContentBaseName) "-" " ") }}"
date: {{ .Date | time.Format "2006-01-02" }}
draft: true
---
