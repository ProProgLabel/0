```{=latex}
\begin{center}
{\Large\bfseries 주 주 명 부}
\end{center}
```

```{=latex}
\noindent\textbf{회사명:} $company.name$ \hfill \textbf{기준일자:} $document.date$
```

| 성명 | 주민등록번호(생년월일) | 주소 | 전화번호 | 주식수(주) | 주당액면가액(원) | 금액(원) | 지분율(%) | 대주주와의 관계 |
|---|---|---|---|---:|---:|---:|---:|---|
$#shareholders$| $name$ | $resident_number$ | $address$ | $phone$ | $shares$ | $par_value$ | $amount$ | $percentage$ | $relation$ |
$/shareholders$| **합계** | | | | **$computed.total_shares$** | - | **$computed.total_amount$** | **$computed.total_percentage$** | |

```{=latex}
\begin{center}
위 주주명부가 정당함을 증명합니다.
\end{center}
```
