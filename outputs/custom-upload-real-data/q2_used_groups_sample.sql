SELECT * FROM (SELECT part1, part2, str1, str2, str3, str4, str5 FROM default.ods_custom_upload_data WHERE part1 = 'attack_ip_analysis' AND part2 = 'attack_ip_filter' LIMIT 3) t1
UNION ALL
SELECT * FROM (SELECT part1, part2, str1, str2, str3, str4, str5 FROM default.ods_custom_upload_data WHERE part1 = 'af_rule_id' AND part2 = 'low_trusted_ips_id' LIMIT 3) t2
UNION ALL
SELECT * FROM (SELECT part1, part2, str1, str2, str3, str4, str5 FROM default.ods_custom_upload_data WHERE part1 = 'af_rule_id' AND part2 = 'low_trusted_waf_id' LIMIT 3) t3
UNION ALL
SELECT * FROM (SELECT part1, part2, str1, str2, str3, str4, str5 FROM default.ods_custom_upload_data WHERE part1 = 'af_rule_id' AND part2 = 'high_trusted_ips_id' LIMIT 3) t4
UNION ALL
SELECT * FROM (SELECT part1, part2, str1, str2, str3, str4, str5 FROM default.ods_custom_upload_data WHERE part1 = 'af_rule_id' AND part2 = 'high_trusted_waf_id' LIMIT 3) t5
