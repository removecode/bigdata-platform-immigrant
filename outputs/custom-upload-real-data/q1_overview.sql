SELECT part1,
       part2,
       count(*) AS row_cnt,
       count(DISTINCT str1) AS distinct_str1,
       sum(CASE WHEN str1 IS NULL THEN 1 ELSE 0 END) AS null_str1,
       sum(CASE WHEN str1 = '' THEN 1 ELSE 0 END) AS empty_str1,
       sum(CASE WHEN str1 <> trim(str1) THEN 1 ELSE 0 END) AS padded_str1,
       min(length(str1)) AS min_len,
       max(length(str1)) AS max_len,
       sum(CASE WHEN str2 IS NOT NULL THEN 1 ELSE 0 END) AS str2_not_null,
       sum(CASE WHEN str3 IS NOT NULL THEN 1 ELSE 0 END) AS str3_not_null,
       sum(CASE WHEN str4 IS NOT NULL THEN 1 ELSE 0 END) AS str4_not_null,
       sum(CASE WHEN str5 IS NOT NULL THEN 1 ELSE 0 END) AS str5_not_null
FROM default.ods_custom_upload_data
GROUP BY part1, part2
ORDER BY part1, part2
