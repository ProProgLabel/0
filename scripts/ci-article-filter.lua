-- ci-article-filter.lua
-- ## 헤더(조번호)와 그 뒤 내용을 \begin{articlerow}{제N조}...\end{articlerow}로 래핑
-- # 헤더(장 제목)는 \section[frame] 그대로 유지

function Pandoc(doc)
  local new_blocks = {}
  local i = 1
  while i <= #doc.blocks do
    local block = doc.blocks[i]

    if block.t == "Header" and block.level == 2 then
      -- 조번호 헤더 발견
      local art_num = pandoc.utils.stringify(block)

      -- 뒤따르는 내용 수집 (다음 헤더 또는 RawBlock이 나올 때까지)
      local content_blocks = {}
      i = i + 1
      while i <= #doc.blocks do
        local b = doc.blocks[i]
        if b.t == "Header" or b.t == "RawBlock" then
          break
        end
        table.insert(content_blocks, b)
        i = i + 1
      end

      -- \begin{articlerow}{조번호} 삽입
      table.insert(new_blocks, pandoc.RawBlock("latex",
        "\\begin{articlerow}{" .. art_num .. "}"))

      -- 내용 블록 그대로 삽입 (pandoc이 LaTeX로 변환)
      for _, cb in ipairs(content_blocks) do
        table.insert(new_blocks, cb)
      end

      -- \end{articlerow} 삽입
      table.insert(new_blocks, pandoc.RawBlock("latex",
        "\\end{articlerow}"))

    else
      -- 장 헤더(#), 일반 단락 등은 그대로 유지
      table.insert(new_blocks, block)
      i = i + 1
    end
  end

  doc.blocks = new_blocks
  return doc
end
