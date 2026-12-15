--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread, rivet_ring, rivet_stamp, rivet_said

do
	local map, files, shift = "1 0 3051 1270 3064 0 3150 1300 3162 3364 3170 0 3172 4504 3188 49 3189 63 3192 64 3193 63 3194 65 3195 63 3196 49 3198 243 3199 297 3200 298 3201 297 3202 307 3203 297 3204 316 3205 297 3206 325 3207 297 3208 334 3209 297 3210 344 3211 297 3212 352 3213 297 3214 360 3215 297 3216 369 3217 297 3218 376 3219 297 3220 388 3221 297 3222 396 3223 297 3224 408 3225 297 3226 420 3227 297 3228 429 3229 297 3230 441 3231 297 3232 450 3233 297 3234 460 3235 297 3236 469 3237 297 3238 483 3239 297 3240 491 3241 297 3242 500 3243 297 3244 509 3245 297 3246 520 3247 297 3248 529 3249 297 3250 539 3251 297 3252 547 3253 297 3254 559 3255 297 3256 566 3257 297 3258 575 3259 297 3260 583 3261 297 3262 595 3263 297 3264 607 3265 297 3266 619 3267 297 3268 627 3269 297 3270 636 3271 297 3272 645 3273 297 3274 654 3275 297 3276 667 3277 297 3278 678 3279 297 3280 689 3281 297 3282 701 3283 297 3284 713 3285 297 3286 725 3287 297 3288 733 3289 297 3290 745 3291 297 3292 757 3293 297 3294 770 3295 297 3296 781 3297 297 3298 793 3299 297 3300 804 3301 297 3302 243 3304 854 3305 855 3307 857 3308 858 3311 861 3312 862 3315 865 3316 866 3317 867 3319 869 3320 870 3322 872 3323 873 3326 876 3327 878 3328 879 3330 881 3333 883 3337 887 3340 888 3343 889 3345 891 3349 895 3350 896 3351 897 3352 898 3353 900 3361 898 3363 925 3364 934 3368 936 3369 937 3370 938 3373 941 3374 942 3375 943 3378 946 3379 947 3380 946 3382 992 3383 993 3384 992 3386 996 3387 997 3388 996 3390 1000 3391 1001 3394 1000 3396 1004 3397 1005 3398 1004 3400 1008 3401 1009 3402 1010 3403 1009 3405 1013 3406 1014 3407 1013 3409 1017 3410 1018 3411 1017 3413 1072 3414 1075 3418 1077 3419 1078 3420 1079 3421 1078 3422 1080 3423 1078 3424 1081 3425 1078 3426 1077 3428 1086 3429 1087 3430 1089 3431 1091 3432 1092 3433 1093 3434 1094 3435 1095 3436 1096 3437 1097 3438 1089 3439 1103 3441 1105 3442 1106 3445 1109 3446 1110 3447 1111 3451 1115 3452 1116 3469 1117 3473 1122 3474 1123 3475 1124 3479 1127 3480 1129 3496 1130 3509 1132 3510 1133 3513 1136 3514 1133 3516 1128 3538 1140 3539 1141 3540 1142 3541 1143 3543 1145 3544 1146 3547 1149 3550 1150 3556 1151 3569 1152 3572 1153 3574 1154 3576 1156 3578 1158 3579 1159 3582 1162 3584 1163 3586 1165 3587 1166 3604 1167 3607 1170 3608 1167 3610 1233 3611 1234 3612 1235 3615 1238 3616 1239 3617 1240 3619 1242 3620 1243 3621 1244 3622 1245 3627 1256 3629 1270 3630 1282 3632 1284 3633 1285 3636 1288 3637 1285 3639 1270 3649 1271 3662 1324 3663 1325 3669 1326 3675 1327 3677 1329 3678 1330 3682 1333 3685 1334 3687 1335 3689 1336 3702 1337 3704 1338 3705 1339 3706 1341 3707 1349 3710 1352 3711 1353 3727 1352 3729 1356 3730 1357 3736 1358 3749 1359 3750 1360 3753 1363 3754 1364 3760 1366 3761 1367 3764 1370 3767 1372 3768 1373 3771 1374 3774 1375 3775 1376 3776 1378 3786 1379 3787 1380 3792 1386 3793 1387 3799 1388 3800 1389 3803 1391 3804 1392 3805 1393 3809 1397 3810 1398 3813 1401 3815 1403 3816 1404 3817 1405 3819 1406 3821 1407 3825 1411 3826 1412 3827 1413 3829 1414 3832 1417 3833 1414 3835 1421 3836 1422 3837 1423 3840 1426 3841 1427 3844 1429 3845 1430 3849 1433 3850 1430 3852 1436 3874 1438 3880 1440 3881 1441 3884 1444 3885 1445 3888 1448 3891 1449 3894 1437 3897 1452 3920 1454 3926 1456 3927 1457 3930 1460 3931 1461 3932 1462 3938 1464 3941 1465 3942 1466 3945 1469 3946 1471 3949 1472 3952 1475 3954 1476 3957 1453 3960 1479 3982 1481 3988 1482 3994 1484 3995 1485 3996 1486 3999 1489 4001 1490 4004 1480 4007 1493 4030 1495 4036 1496 4042 1497 4055 1499 4056 1500 4059 1503 4060 1504 4063 1507 4064 1508 4070 1510 4075 1512 4076 1513 4079 1516 4080 1517 4083 1520 4084 1521 4088 1524 4089 1525 4090 1526 4093 1529 4095 1531 4096 1532 4101 1536 4102 1537 4103 1538 4106 1541 4112 1543 4115 1546 4116 1547 4119 1494 4122 1550 4145 1552 4151 1553 4164 1555 4165 1556 4168 1559 4169 1560 4172 1551 4175 1564 4176 1566 4179 1565 4191 1569 4192 1570 4198 1571 4204 1573 4205 1574 4208 1577 4210 1578 4215 1579 4216 1580 4218 1581 4220 1582 4223 1623 4225 1625 4226 1626 4229 1629 4230 1630 4236 1631 4239 1633 4240 1634 4241 1635 4242 1636 4243 1637 4244 1638 4245 1639 4246 1640 4247 1641 4248 1642 4250 1645 4251 1646 4255 1650 4256 1651 4257 1652 4262 1657 4263 1658 4269 1659 4275 1660 4276 1661 4278 1662 4279 1663 4280 1664 4282 1665 4285 1666 4288 1668 4289 1669 4290 1671 4293 1672 4297 1676 4298 1677 4304 1680 4305 1681 4306 1682 4309 1685 4313 1691 4314 1692 4315 1693 4321 1694 4334 1696 4335 1697 4338 1700 4339 1701 4342 1702 4359 1704 4360 1705 4363 1708 4364 1709 4365 1710 4366 1711 4369 1712 4371 1713 4374 1714 4377 1715 4378 1716 4380 1718 4381 1719 4384 1722 4385 1723 4392 1818 4394 1822 4395 1823 4396 1824 4402 1826 4406 1835 4407 1836 4409 1838 4413 1839 4420 1840 4423 1841 4427 1845 4429 1838 4433 1848 4434 1838 4436 1853 4437 1854 4438 1855 4440 1857 4441 1858 4447 1859 4449 1861 4450 1862 4451 1863 4455 1867 4460 1868 4461 1867 4463 1886 4465 1888 4466 1889 4467 1888 4469 1892 4470 1900 4471 1901 4472 1900 4473 1920 4474 1900 4475 1941 4476 1900 4477 1966 4478 1900 4479 1983 4480 1900 4481 1892 4483 2085 4484 2086 4487 2087 4489 2089 4490 2090 4491 2089 4493 2093 4494 2094 4497 2095 4500 2098 4523 2095 4525 2102 4526 2103 4528 2105 4529 2106 4532 2107 4536 2111 4537 2107 4539 2114 4540 2115 4542 2116 4544 2118 4545 2119 4547 2121 4548 2122 4552 2126 4553 2122 4555 2130 4556 2131 4557 2133 4560 2134 4561 2135 4562 2136 4563 2137 4567 2141 4568 2142 4569 2143 4570 2144 4571 2145 4575 2149 4576 2145 4578 2152 4579 2153 4580 2154 4584 2157 4585 2158 4588 2161 4589 2162 4590 2163 4592 2165 4593 2166 4594 2167 4597 2170 4598 2171 4601 2174 4602 2175 4605 2176 4606 2177 4610 2181 4611 2182 4612 2183 4615 2186 4616 2187 4617 2188 4618 2189 4620 2190 4621 2191 4622 2192 4623 2193 4624 2194 4625 2195 4628 2197 4629 2198 4630 2199 4633 2202 4634 2203 4635 2204 4636 2205 4637 2206 4638 2205 4640 2209 4641 2210 4642 2211 4643 2212 4644 2213 4647 2216 4648 2217 4649 2218 4650 2219 4651 2220 4654 2223 4656 2225 4657 2226 4661 2230 4662 2231 4663 2232 4664 2233 4665 2234 4668 2237 4669 2238 4671 2240 4672 2241 4674 2243 4678 2247 4679 2248 4680 2249 4682 2251 4683 2252 4685 2254 4688 2257 4689 2258 4692 2261 4693 2262 4694 2264 4697 2266 4698 2267 4701 2271 4703 2273 4704 2274 4705 2275 4708 2278 4711 2279 4714 2280 4715 2281 4716 2282 4718 2284 4721 2287 4724 2291 4725 2292 4726 2293 4729 2296 4732 2297 4735 2298 4736 2299 4737 2300 4741 2304 4743 2305 4745 2306 4747 2308 4748 2309 4751 2310 4752 2311 4756 2315 4757 2316 4758 2317 4761 2320 4762 2321 4763 2322 4764 2323 4765 2324 4767 2326 4768 2327 4769 2328 4772 2332 4775 2333 4777 2335 4780 2339 4783 2340 4785 2342 4788 2346 4791 2347 4793 2349 4796 2353 4797 2354 4803 2363 4804 2364 4805 2365 4808 2368 4809 2369 4810 2370 4813 2373 4816 2374 4829 2375 4830 2376 4831 2377 4833 2378 4845 2379 4847 2377 4851 2386 4852 2387 4853 2389 4856 2390 4859 2393 4861 2394 4862 2395 4863 2396 4864 2398 4867 2399 4868 2400 4878 2401 4881 2402 4882 2403 4884 2405 4885 2406 4888 2409 4889 2410 4891 2412 4896 2417 4901 2421 4902 2422 4903 2423 4904 2424 4905 2425 4906 2426 4908 2428 4909 2429 4914 2434 4915 2435 4925 2434 4927 2440 4928 2441 4929 2442 4932 2445 4933 2446 4934 2447 4935 2448 4937 2450 4938 2451 4939 2452 4942 2455 4943 2456 4947 2460 4948 2461 4951 2464 4952 2465 4953 2466 4955 2468 4956 2469 4969 2470 4974 2473 4975 2475 4979 2476 4980 2477 4992 2478 4995 2481 4997 2483 4998 2484 4999 2485 5001 2486 5002 2487 5011 2488 5021 2490 5022 2496 5028 2502 5029 2503 5030 2504 5032 2506 5033 2507 5034 2508 5035 2509 5036 2511 5039 2512 5043 2516 5044 2512 5046 2519 5047 2520 5048 2521 5054 2522 5055 2523 5056 2524 5057 2525 5058 2526 5060 2527 5061 2528 5062 2529 5063 2530 5064 2531 5065 2532 5066 2533 5067 2534 5068 2535 5069 2536 5071 2538 5072 2539 5073 2540 5074 2541 5075 2542 5076 2543 5077 2544 5078 2545 5079 2546 5080 2547 5081 2548 5082 2549 5083 2550 5086 2553 5089 2554 5090 2555 5091 2556 5092 2557 5093 2558 5094 2559 5095 2560 5096 2561 5097 2562 5099 2564 5100 2565 5103 2568 5104 2569 5105 2571 5106 2573 5107 2574 5108 2575 5109 2576 5110 2577 5111 2578 5112 2579 5113 2582 5115 2584 5116 2585 5117 2586 5118 2587 5119 2588 5120 2584 5121 2591 5122 2592 5123 2593 5124 2594 5125 2591 5126 2573 5127 2598 5128 2599 5129 2601 5130 2610 5131 2629 5132 2630 5133 2629 5135 2634 5136 2635 5137 2636 5138 2637 5139 2638 5141 2640 5142 2641 5155 2643 5156 2644 5159 2647 5161 2649 5162 2650 5164 2652 5165 2653 5166 2654 5171 2659 5174 2660 5177 2661 5180 2664 5182 2666 5183 2667 5185 2669 5186 2670 5187 2671 5192 2676 5195 2677 5196 2678 5200 2682 5203 2683 5206 2686 5208 2688 5209 2689 5210 2690 5211 2691 5214 2694 5217 2697 5218 2698 5219 2699 5222 2700 5226 2704 5251 2709 5253 2711 5254 2712 5256 2714 5257 2715 5260 2718 5261 2719 5263 2721 5264 2722 5267 2725 5268 2726 5271 2729 5282 2731 5286 2732 5292 2826 5294 2839 5295 2840 5301 2842 5302 2843 5303 2842 5304 2844 5305 2842 5306 2845 5307 2842 5308 2840 5310 2851 5311 2852 5317 2853 5323 2854 5336 2856 5337 2857 5340 2860 5342 2862 5343 2863 5346 2866 5347 2867 5348 2868 5349 2869 5351 2871 5352 2872 5368 2873 5371 2874 5390 2875 5391 2876 5397 2877 5403 2878 5405 2880 5406 2881 5408 2882 5409 2883 5411 2885 5412 2886 5413 2887 5415 2889 5416 2890 5421 2895 5422 2896 5424 2898 5425 2899 5431 2900 5432 2901 5436 2906 5437 2907 5438 2908 5439 2909 5441 3058 5442 3059 5448 3060 5449 3061 5452 3064 5453 3065 5459 3066 5461 3067 5462 3068 5464 3070 5465 3071 5467 3072 5469 3073 5473 3079 5474 3080 5480 3081 5482 3083 5483 3084 5486 3086 5490 3089 5491 3090 5495 3095 5496 3097 5502 3098 5503 3099 5507 3096 5519 3118 5520 3119 5521 3120 5534 3121 5540 3171 5541 3172 5542 3171 5544 3195 5545 3196 5546 3195 5548 3199 5549 3200 5562 3202 5563 3203 5564 3204 5568 3208 5569 3204 5571 3213 5572 3215 5578 3217 5579 3218 5582 3221 5583 3222 5586 3225 5588 3227 5589 3228 5590 3229 5593 3232 5594 3233 5595 3234 5598 3237 5600 3238 5601 3237 5603 3214 5627 3242 5628 3244 5634 3246 5635 3247 5638 3250 5639 3251 5641 3252 5644 3254 5645 3255 5649 3258 5651 3259 5652 3258 5654 3243 5677 3308 5679 3310 5680 3315 5681 3316 5682 3315 5683 3324 5684 3315 5685 3310 5687 3370 5688 3371 5689 3370 5691 3374 5692 3375 5693 3374 5695 3380 5696 3381 5702 3382 5708 3383 5710 3385 5711 3386 5714 3389 5716 3390 5717 3391 5719 3392 5720 3393 5722 3395 5723 3396 5727 3399 5728 3396 5730 3402 5731 3403 5737 3404 5743 3405 5744 3406 5745 3407 5748 3410 5749 3411 5750 3412 5763 3414 5764 3415 5776 3421 5777 3422 5790 3423 5791 3424 5793 3426 5794 3427 5807 3428 5820 3430 5821 3431 5825 3435 5828 3440 5829 3441 5835 3442 5848 3443 5849 3444 5850 3445 5851 3446 5853 3448 5854 3449 5855 3450 5856 3451 5858 3453 5859 3454 5865 3455 5866 3456 5870 3460 5873 3497 5874 3498 5875 3499 5878 3502 5879 3503 5881 3505 5882 3506 5887 3511 5888 3512 5889 3513 5892 3516 5893 3517 5895 3519 5896 3520 5901 3657 5902 3658 5904 3660 5905 3661 5908 3664 5909 3665 5912 3668 5913 3669 5916 3672 5917 3673 5920 3676 5921 3677 5924 3680 5925 3681 5928 3684 5929 3685 5932 3688 5934 3690 5935 3691 5936 3690 5937 3692 5938 3690 5939 3693 5940 3690 5941 3694 5942 3690 5943 3695 5944 3690 5945 3696 5946 3690 5947 3697 5948 3690 5949 3698 5950 3690 5951 3699 5952 3690 5953 3700 5954 3690 5955 3701 5956 3690 5957 3702 5958 3690 5959 3703 5960 3690 5961 3704 5962 3690 5963 3705 5964 3690 5965 3706 5966 3690 5967 3707 5968 3690 5969 3708 5970 3690 5971 3709 5972 3690 5973 3710 5974 3690 5975 3711 5976 3690 5977 3712 5978 3690 5979 3713 5980 3690 5981 3714 5982 3690 5983 3715 5984 3690 5985 3716 5986 3690 5987 3717 5988 3690 5989 3718 5990 3690 5991 3719 5992 3690 5993 3720 5994 3690 5995 3721 5996 3690 5997 3722 5998 3690 5999 3723 6000 3690 6001 3724 6002 3690 6003 3725 6004 3690 6005 3726 6006 3690 6007 3727 6008 3690 6009 3728 6010 3690 6011 3729 6012 3690 6013 3730 6014 3690 6015 3731 6016 3690 6017 3732 6018 3690 6019 3733 6020 3690 6021 3734 6022 3690 6023 3735 6024 3690 6025 3736 6026 3690 6027 3688 6029 3741 6030 3742 6032 3744 6033 3746 6034 3744 6035 3753 6036 3744 6037 3768 6038 3744 6039 3775 6040 3744 6041 3784 6042 3744 6043 3793 6044 3744 6045 3800 6046 3744 6047 3807 6048 3744 6049 3816 6050 3744 6051 3825 6052 3744 6053 3834 6054 3744 6055 3843 6056 3744 6057 3854 6058 3744 6059 3863 6060 3744 6061 3872 6062 3744 6063 3883 6064 3744 6065 3890 6066 3744 6067 3901 6068 3744 6069 3909 6070 3744 6071 3742 6073 3914 6074 3915 6076 3917 6077 3919 6078 3917 6079 3928 6080 3917 6081 3941 6082 3917 6083 3952 6084 3917 6085 3959 6086 3917 6087 3968 6088 3917 6089 3981 6090 3917 6091 3988 6092 3917 6093 3995 6094 3917 6095 4002 6096 3917 6097 4009 6098 3917 6099 4015 6100 3917 6101 3915 6103 4020 6104 4021 6105 4022 6106 4021 6107 4023 6108 4021 6109 4020 6111 4028 6112 4029 6113 4030 6114 4029 6115 4031 6116 4029 6117 4032 6118 4029 6119 4033 6120 4029 6121 4028 6123 4039 6124 4040 6125 4041 6126 4040 6127 4042 6128 4040 6129 4043 6130 4040 6131 4039 6133 4048 6134 4049 6135 4050 6136 4049 6137 4051 6138 4049 6139 4052 6140 4049 6141 4053 6142 4049 6143 4054 6144 4049 6145 4055 6146 4049 6147 4056 6148 4049 6149 4057 6150 4049 6151 4058 6152 4049 6153 4059 6154 4049 6155 4060 6156 4049 6157 4061 6158 4049 6159 4062 6160 4049 6161 4063 6162 4049 6163 4064 6164 4049 6165 4065 6166 4049 6167 4066 6168 4049 6169 4067 6170 4049 6171 4068 6172 4049 6173 4069 6174 4049 6175 4070 6176 4049 6177 4071 6178 4049 6179 4072 6180 4049 6181 4073 6182 4049 6183 4074 6184 4049 6185 4075 6186 4049 6187 4076 6188 4049 6189 4077 6190 4049 6191 4078 6192 4049 6193 4079 6194 4049 6195 4080 6196 4049 6197 4081 6198 4049 6199 4082 6200 4049 6201 4083 6202 4049 6203 4084 6204 4049 6205 4085 6206 4049 6207 4048 6209 4090 6210 4091 6211 4092 6212 4091 6213 4093 6214 4091 6215 4094 6216 4091 6217 4095 6218 4091 6219 4096 6220 4091 6221 4090 6223 4101 6224 4102 6225 4103 6226 4102 6227 4104 6228 4102 6229 4105 6230 4102 6231 4106 6232 4102 6233 4107 6234 4102 6235 4108 6236 4102 6237 4109 6238 4102 6239 4110 6240 4102 6241 4111 6242 4102 6243 4112 6244 4102 6245 4113 6246 4102 6247 4114 6248 4102 6249 4115 6250 4102 6251 4116 6252 4102 6253 4117 6254 4102 6255 4118 6256 4102 6257 4119 6258 4102 6259 4120 6260 4102 6261 4121 6262 4102 6263 4122 6264 4102 6265 4123 6266 4102 6267 4124 6268 4102 6269 4125 6270 4102 6271 4126 6272 4102 6273 4127 6274 4102 6275 4128 6276 4102 6277 4129 6278 4102 6279 4130 6280 4102 6281 4131 6282 4102 6283 4132 6284 4102 6285 4133 6286 4102 6287 4134 6288 4102 6289 4135 6290 4102 6291 4136 6292 4102 6293 4137 6294 4102 6295 4138 6296 4102 6297 4139 6298 4102 6299 4140 6300 4102 6301 4101 6303 4147 6304 4148 6305 4149 6306 4148 6307 4150 6308 4148 6309 4151 6310 4148 6311 4153 6314 4154 6315 4153 6316 4155 6317 4153 6318 4156 6319 4153 6320 4157 6321 4153 6323 4160 6324 4153 6325 4162 6326 4153 6327 4164 6330 4165 6331 4164 6332 4166 6333 4164 6335 4169 6336 4164 6337 4172 6340 4173 6341 4172 6342 4174 6343 4172 6344 4175 6345 4172 6346 4176 6347 4172 6348 4177 6349 4172 6351 4180 6352 4172 6353 4182 6354 4172 6355 4184 6358 4185 6359 4184 6360 4186 6361 4184 6363 4189 6364 4184 6365 4191 6366 4184 6367 4192 6368 4184 6369 4193 6370 4184 6371 4194 6372 4184 6373 4195 6374 4184 6375 4197 6378 4198 6379 4197 6380 4199 6381 4197 6383 4202 6384 4197 6385 4204 6386 4197 6387 4206 6390 4207 6391 4206 6392 4208 6393 4206 6395 4211 6396 4206 6397 4213 6398 4206 6399 4214 6400 4206 6401 4147 6403 4221 6404 4222 6405 4223 6406 4222 6407 4224 6408 4222 6409 4225 6410 4222 6411 4226 6412 4222 6413 4227 6414 4222 6415 4228 6416 4222 6417 4229 6418 4222 6419 4230 6420 4222 6421 4231 6422 4222 6423 4232 6424 4222 6425 4233 6426 4222 6427 4221 6429 4239 6430 4240 6431 4241 6433 4243 6434 4244 6437 4247 6438 4248 6439 4249 6441 4251 6442 4252 6443 4253 6444 4254 6447 4257 6448 4254 6450 4263 6451 4264 6452 4265 6455 4268 6456 4269 6458 4270 6459 4271 6460 4272 6461 4271 6463 4278 6464 4279 6465 4280 6468 4283 6471 4284 6472 4285 6474 4287 6475 4288 6478 4291 6479 4292 6480 4293 6481 4294 6483 4296 6484 4297 6487 4300 6488 4301 6489 4300 6491 4308 6492 4309 6493 4310 6496 4313 6497 4310 6499 4319 6500 4320 6501 4319 6503 4326 6504 4327 6505 4328 6507 4329 6508 4328 6510 4334 6511 4335 6514 4336 6517 4339 6518 4340 6521 4343 6522 4344 6525 4347 6526 4344 6528 4352 6529 4353 6530 4352 6532 4368 6533 4369 6534 4370 6535 4371 6536 4372 6537 4373 6538 4374 6539 4375 6540 4376 6541 4377 6542 5033 6543 5034 6544 5035 6545 5036 6546 5037 6547 5038 6549 5040 6550 5041 6552 5042 6553 5043 6554 5044 6555 5045 6556 5046 6557 5047 6558 5048 6559 5042 6561 5051 6563 5052 6564 5053 6565 5054 6566 5055 6567 5056 6568 5057 6569 5051 6572 5060 6574 5061 6575 5062 6576 5063 6577 5064 6578 5065 6579 5066 6580 5060 6583 5041 6584 5060 6586 5071 6587 5072 6591 5073 6593 5074 6594 5075 6595 5076 6596 5077 6597 5078 6598 5079 6599 5080 6600 5073 6603 5083 6605 5084 6606 5085 6607 5086 6608 5087 6609 5088 6610 5089 6611 5090 6612 5083 6616 5072 6617 5083 6619 5096 6620 5097 6623 5098 6625 5099 6626 5100 6627 5101 6628 5102 6629 5103 6630 5104 6631 5098 6634 5107 6636 5108 6637 5109 6638 5110 6639 5111 6640 5112 6641 5113 6642 5107 6645 5116 6646 5117 6647 5118 6648 5119 6649 5120 6650 5121 6651 5122 6653 5123 6654 5124 6656 5125 6657 5126 6658 5127 6659 5128 6660 5129 6661 5130 6662 5131 6663 5124 6667 5116 6668 5135 6669 5097 6670 5135 6672 5139 6673 5140 6674 5142 6675 5143 6676 5144 6677 5145 6678 5146 6679 5147 6680 5148 6681 5149 6682 5140 6683 5139 6685 5157 6686 5158 6687 5160 6691 5161 6693 5162 6694 5163 6695 5164 6696 5165 6697 5166 6698 5167 6699 5161 6702 5170 6704 5171 6705 5172 6706 5173 6707 5174 6708 5175 6709 5176 6710 5170 6713 5179 6715 5180 6716 5181 6717 5182 6718 5183 6719 5184 6720 5185 6721 5186 6722 5179 6725 5189 6729 5190 6730 5191 6731 5192 6732 5193 6733 5194 6734 5195 6737 5189 6738 5198 6742 5199 6744 5200 6745 5201 6747 5203 6749 5204 6756 5198 6757 5209 6761 5210 6762 5211 6763 5212 6764 5213 6765 5214 6768 5209 6771 5160 6774 5219 6775 5220 6779 5224 6780 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "rivet/prelude.rivet", 1226, "hero.rivet", 1248, "rivet/hits.rivet", 1808, "foes.rivet", 1869, "fight.rivet", 2815, "looks.rivet", 2903, "moves.rivet", 3043, "shop.rivet", 3162, "skills.rivet", 3299, "rivet/language.rivet", 3589, "rivet/text.rivet", 4216, "screen.rivet", 4359, "world.rivet", 5027, "main.rivet", 5221}, debug.info(1, "l") - 17
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- The last calls the server heard, for a stop to name. `rivet_stamp` is
	-- the frame's clock in ms times 4096, and a row holds it plus the
	-- remote's number. `rivet_said[n]` is that remote's name, its reader when
	-- its values come packed (or false), then how to write each value: an
	-- enum by its cases' names, an Instance by its place (`i`), a string in
	-- quotes (`s`), a case with values by its name (`c`), an `Aim` by its
	-- point and part (`a`). An input struct's press, release or change
	-- comes after the remotes, named by its event, `Fishing.cast.Pressed`.
	rivet_said, rivet_stamp = {}, os.clock() * 1000 // 1 * 4096

	do
		local first = table.create(4, false)
		local row = first

		for _ = 2, 12 do
			row[1] = table.create(4, false)
			row = row[1]
		end

		row[1] = first
		rivet_ring = first
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		rivet_stamp = os.clock() * 1000 // 1 * 4096
	end)

	local function said(v: any, how: any): string
		if v == nil then
			return "nil"
		elseif type(how) == "table" then
			return `.{how[v + 1]}`
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "s" then
			return string.format("%q", v)
		elseif how == "a" and type(v) == "table" then
			return `at: {said(v.at)}, part: {said(v.part, "i")}`
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		elseif typeof(v) == "Vector2" then
			return `Vector2({v.X}, {v.Y})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	-- A call of remote `n` as a stop writes it, from what came with it: the
	-- player, the call's number when `numbered`, then the values.
	local function call_text(n: number, numbered: boolean, player: Player, ...: any): string
		local remote = rivet_said[n]
		local values = if numbered then table.pack(select(2, ...)) else table.pack(...)
		local first = 1

		if remote[2] then
			local read = table.pack(pcall(remote[2], table.unpack(values, 1, values.n)))

			if read[1] and read[2] then
				values, first = read, 3
			end
		end

		local out = {}

		for k = 3, #remote do
			out[k - 2] = said(values[first + k - 3], remote[k])
		end

		return `{player.Name} ({player.UserId}): {remote[1]}({table.concat(out, ", ")})`
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`

				if heard then
					text ..= `, sent by {call_text(heard, stopped ~= nil, ...)}`
				end

				local rows, row, now = {}, rivet_ring, os.clock()

				for _ = 1, 12 do
					if row[2] then
						local call = call_text(row[3] % 4096, false, row[2], table.unpack(row, 4, 4))
						local ago = now - row[3] // 4096 / 1000
						table.insert(rows, `\n    {call}, {string.format("%.1f", math.max(ago, 0))} s before`)
					end

					row = row[1]
				end

				if #rows > 0 then
					text ..= "\n  the last calls the server heard, oldest first:" .. table.concat(rows)
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function rivet_run(f: (...any) -> (), ...)
	local ok, message = pcall(f, ...)

	if not ok then
		task.spawn(error, message, 0)
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_list_remove(list: { any }, i: number, ...): any
	if i < 1 or i > #list then
		error(`no place {i} in a list of {#list}`, 2)
	end

	return table.remove(list, i)
end

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
end

local function rivet_sub_list(list: { any }, a: number, b: number): { any }
	if b < a then
		return {}
	end

	if a < 1 or b > #list then
		error(`no place {if a < 1 then a else b} in a list of {#list}`, 2)
	end

	return table.move(list, a, b, 1, table.create(b - a + 1))
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_set_of(list: { any }): { [any]: true }
	local set = {}

	for _, v in list do
		set[v] = true
	end

	return set
end

local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local rivet_owned = setmetatable({}, { __mode = "k" })

local function rivet_until<T>(item: T, owner: Instance): T
	local bag = rivet_owned[owner]

	if bag == nil then
		bag = { connections = {}, threads = setmetatable({}, { __mode = "k" }) }
		rivet_owned[owner] = bag

		owner.Destroying:Connect(function()
			rivet_owned[owner] = nil

			for _, connection in bag.connections do
				connection:Disconnect()
			end

			for thread in bag.threads do
				if not pcall(task.cancel, thread) then
					task.defer(task.cancel, thread)
				end
			end
		end)
	end

	if type(item) == "thread" then
		bag.threads[item] = true
	else
		table.insert(bag.connections, item)
	end

	return item
end

local rivet_tied = 0
local rivet_lives = {}
rivet_lives.__index = rivet_lives
local rivet_weak = { __mode = "k" }

local function rivet_untie(item: any)
	if type(item) == "thread" then
		if not pcall(task.cancel, item) then
			task.defer(task.cancel, item)
		end
	elseif type(item) == "function" then
		task.spawn(item)
	else
		item:Disconnect()
	end
end

local function rivet_tie<T>(item: T, life: any): T
	local items = life.items

	if items == true then
		rivet_untie(item)

		if type(item) == "thread" then
			return coroutine.create(function() end) :: any
		end

		return item
	end

	if not items then
		if type(item) ~= "thread" then
			local a = life.a

			if not a then
				life.a = item
				return item
			end

			local b = life.b

			if not b then
				if a ~= item then
					life.b = item
				end

				return item
			elseif b == item then
				return item
			elseif a == item then
				life.a, life.b = b, item
				return item
			end
		end

		items = {}
		life.items = items
		local a, b = life.a, life.b

		if a then
			rivet_tied += 1
			items[a] = rivet_tied
			life.a = false
		end

		if b then
			rivet_tied += 1
			items[b] = rivet_tied
			life.b = false
		end
	end

	rivet_tied += 1

	if type(item) == "thread" then
		local threads = life.threads

		if not threads then
			threads = setmetatable({}, rivet_weak)
			life.threads = threads
		end

		threads[item] = rivet_tied
	else
		items[item] = rivet_tied
	end

	return item
end

local function rivet_loose(life: any, item: any)
	local items = life.items

	if items then
		if items ~= true then
			items[item] = nil
		end
	elseif life.a == item then
		life.a, life.b = life.b, false
	elseif life.b == item then
		life.b = false
	end
end

local function rivet_last_first(x: any, y: any): boolean
	return x[1] > y[1]
end

local function rivet_life_end(life: any)
	local items = life.items

	if items == true then
		return
	end

	life.items = true
	local up = life.up

	if up then
		if getmetatable(up) == rivet_lives then
			rivet_loose(up, life)
		else
			up:Disconnect()
		end
	end

	if not items then
		local a, b = life.a, life.b

		if b then
			if type(b) == "table" then
				b:Disconnect()
			else
				rivet_untie(b)
			end
		end

		if a then
			if type(a) == "table" then
				a:Disconnect()
			else
				rivet_untie(a)
			end
		end

		return
	end

	local ending = {}

	for item, n in items do
		table.insert(ending, { n, item })
	end

	local threads = life.threads

	if threads then
		for thread, n in threads do
			table.insert(ending, { n, thread })
		end
	end

	table.sort(ending, rivet_last_first)

	for _, e in ending do
		rivet_untie(e[2])
	end
end

rivet_lives.Disconnect = rivet_life_end

function rivet_lives.Connect(life: any, f: () -> ()): any
	rivet_tie(f, life)

	return {
		Disconnect = function()
			rivet_loose(life, f)
		end,
	}
end

local function rivet_life(within: any?): any
	local life = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)

	if within == nil then
		return life
	end

	if getmetatable(within) == rivet_lives then
		life.up = within
		rivet_tie(life, within)
	else
		life.up = within.Destroying:Connect(function()
			rivet_life_end(life)
		end)
	end

	return life
end

local rivet_in_players = game:GetService("Players")
local rivet_in_list = {}
local rivet_in_waits = {}
local rivet_live = { players = {}, heard = {} }

function rivet_live.run(h: any, player: Player)
	local l = rivet_live.players[player]

	if h.live and l ~= nil and l.life ~= nil and h.lives[player] == nil then
		local life = rivet_life()
		h.lives[player] = life
		task.spawn(h.f, player, l.body, life)
	end
end

function rivet_live.stop(player: Player)
	local l = rivet_live.players[player]

	if l == nil then
		return
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)
	local life = l.life
	l.life = nil
	l.body = nil

	if life == nil then
		return
	end

	for _, h in table.clone(rivet_live.heard) do
		local own = h.lives[player]

		if own ~= nil then
			h.lives[player] = nil
			rivet_life_end(own)
		end
	end

	rivet_life_end(life)
end

function rivet_live.begin(player: Player, l: any, body: Instance): boolean
	local humanoid = body:FindFirstChild("Humanoid")
	local root = body:FindFirstChild("HumanoidRootPart")

	if not body:IsA("Model") or humanoid == nil or not humanoid:IsA("Humanoid") or root == nil or not root:IsA("BasePart") then
		return false
	end

	for _, c in l.hears do
		c:Disconnect()
	end

	table.clear(l.hears)

	if humanoid.Health <= 0 then
		return true
	end

	local life = rivet_life()
	l.body = body
	l.life = life

	local function gone()
		if l.life == life then
			rivet_live.stop(player)
		end
	end

	table.insert(l.hears, humanoid:GetPropertyChangedSignal("Health"):Connect(function()
		if humanoid.Health <= 0 then
			gone()
		end
	end))

	table.insert(l.hears, humanoid.Died:Connect(gone))
	table.insert(l.hears, body.Destroying:Connect(gone))

	for _, h in table.clone(rivet_live.heard) do
		rivet_live.run(h, player)
	end

	return true
end

function rivet_live.start(player: Player, body: Instance?)
	rivet_live.stop(player)
	local l = rivet_live.players[player]

	if l == nil or body == nil or rivet_live.begin(player, l, body) then
		return
	end

	table.insert(l.hears, body.ChildAdded:Connect(function()
		if l.life == nil and player.Character == body then
			rivet_live.begin(player, l, body)
		end
	end))
end

function rivet_live.of(player: Player): any
	local l = rivet_live.players[player]
	return if l == nil then nil else l.life
end

local function rivet_in_come(player: Player)
	rivet_in_waits[player] = nil

	if player.Parent == nil or table.find(rivet_in_list, player) ~= nil then
		return
	end

	table.insert(rivet_in_list, player)
	local l = { body = nil, life = nil, hears = {}, own = {} }
	rivet_live.players[player] = l

	table.insert(l.own, player.CharacterAdded:Connect(function(body)
		rivet_live.start(player, body)
	end))

	table.insert(l.own, player.CharacterRemoving:Connect(function(body)
		if l.body == nil or l.body == body then
			rivet_live.stop(player)
		end
	end))

	rivet_live.start(player, player.Character)
end

local function rivet_in_join(player: Player)
	if rivet_in_waits[player] ~= nil then
		return
	end

	if player.Presence == Enum.PlayerPresence.Connected then
		rivet_in_come(player)
		return
	end

	local watch: any

	watch = player:GetPropertyChangedSignal("Presence"):Connect(function()
		if player.Presence == Enum.PlayerPresence.Connected then
			watch:Disconnect()
			rivet_in_come(player)
		end
	end)

	rivet_in_waits[player] = watch
end

rivet_in_players.PlayerAdded:Connect(rivet_in_join)

rivet_in_players.PlayerRemoving:Connect(function(player: Player)
	local watch = rivet_in_waits[player]

	if watch ~= nil then
		rivet_in_waits[player] = nil
		watch:Disconnect()
	end

	local i = table.find(rivet_in_list, player)

	if i ~= nil then
		table.remove(rivet_in_list, i)
	end

	local l = rivet_live.players[player]

	if l ~= nil then
		rivet_live.stop(player)

		for _, c in l.own do
			c:Disconnect()
		end

		rivet_live.players[player] = nil
	end
end)

for _, player in rivet_in_players:GetPlayers() do
	rivet_in_join(player)
end

local function rivet_playing(): { Player }
	return table.clone(rivet_in_list)
end

function rivet_live.spawned(): any
	return {
		Connect = function(_, f)
			local h = { f = f, lives = {}, live = true }
			table.insert(rivet_live.heard, h)

			for _, player in table.clone(rivet_in_list) do
				rivet_live.run(h, player)
			end

			return {
				Disconnect = function()
					if not h.live then
						return
					end

					h.live = false
					local i = table.find(rivet_live.heard, h)

					if i ~= nil then
						table.remove(rivet_live.heard, i)
					end

					for player, life in h.lives do
						h.lives[player] = nil
						rivet_life_end(life)
					end
				end,
			}
		end,
	}
end

local function rivet_same(a: any, b: any): boolean
	if a == b then
		return true
	elseif type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for k, v in a do
		if not rivet_same(v, b[k]) then
			return false
		end
	end

	for k in b do
		if a[k] == nil then
			return false
		end
	end

	return true
end

local rivet_scope: { any }? = nil

type RivetSet = {
	list: { (any?, string?) -> () },
	live: { [(any?, string?) -> ()]: boolean },
	dead: number,
	one: ((any?, string?) -> ())?,
}

local function rivet_set(): RivetSet
	return { list = {}, live = {}, dead = 0, one = nil }
end

local function rivet_show_each(set: RivetSet, item: any?, field: string?)
	local list, live = set.list, set.live

	for j = 1, #list do
		local show = list[j]

		if live[show] then
			show(item, field)
		end
	end
end

-- Small enough that Luau writes it in place at -O2.
local function rivet_show(set: RivetSet, item: any?, field: string?)
	local one = set.one

	if one ~= nil then
		one(item, field)
	else
		rivet_show_each(set, item, field)
	end
end

-- What follows several of the changes runs once.
local function rivet_show_sets(item: any?, field: string?, ...: RivetSet)
	local ran = {}

	for i = 1, select("#", ...) do
		local set = select(i, ...)
		local list, live = set.list, set.live

		for j = 1, #list do
			local show = list[j]

			if live[show] and not ran[show] then
				ran[show] = true
				show(item, field)
			end
		end
	end
end

-- A set with one function runs it alone, with no walk.
local function rivet_join(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		table.insert(set.list, show)
		set.live[show] = true
		set.one = if #set.list - set.dead == 1 then show else nil
	end
end

local function rivet_leave(sets: { RivetSet }, show: (any?, string?) -> ())
	for _, set in sets do
		if set.live[show] then
			set.live[show] = nil
			set.dead += 1

			if set.dead * 2 > #set.list then
				local list = {}

				for _, f in set.list do
					if set.live[f] then
						table.insert(list, f)
					end
				end

				set.list = list
				set.dead = 0
			end

			set.one = nil

			if #set.list - set.dead == 1 then
				for _, f in set.list do
					if set.live[f] then
						set.one = f
					end
				end
			end
		end
	end
end

local function rivet_follow(instance: Instance, show: () -> (), ...: RivetSet)
	show()
	local sets = { ... }
	rivet_join(sets, show)

	local function stop()
		rivet_leave(sets, show)
	end

	-- A block that takes its Instance away stops it at once: Destroying may
	-- come later, after a change it can no longer read.
	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, instance)
end

local function rivet_remake(owner: Instance, body: () -> (), ...: RivetSet)
	local sets = { ... }
	local made, inner = {}, {}

	local function run()
		local before = {}

		for _, child in owner:GetChildren() do
			before[child] = true
		end

		local outer = rivet_scope
		rivet_scope = inner
		local ok, err = pcall(body)
		rivet_scope = outer

		if not ok then
			error(err, 0)
		end

		for _, child in owner:GetChildren() do
			if not before[child] then
				table.insert(made, child)
			end
		end
	end

	-- What it made goes, with what the blocks inside it made since.
	local function clear()
		for _, stop in inner do
			stop()
		end

		table.clear(inner)

		for _, child in made do
			child:Destroy()
		end

		table.clear(made)
	end

	local function show()
		clear()
		run()
	end

	local function stop()
		rivet_leave(sets, show)
		clear()
	end

	rivet_join(sets, show)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({ Disconnect = stop }, owner)
end

local rivet_shows = {
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	rivet_set(), -- Hero.level
}

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local rivet_names_Item = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}
local rivet_names_Kind = {"BabyShroom", "Shroom", "ElderShroom", "Chicken", "Dummy"}
local rivet_names_Mood = {"Sleeping", "Idling", "Roaming", "Following", "AttackReady", "Attacking", "Resting", "Dead"}

local function rivet_Loot_item(i: Instance): any
	local v = i:GetAttribute("item")
	local c = if type(v) == "string" then table.find(rivet_names_Item, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 8
end

local function rivet_Loot_count(i: Instance): any
	local v = i:GetAttribute("count")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Foe_health(i: Instance): any
	local v = i:GetAttribute("health")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_max_health(i: Instance): any
	local v = i:GetAttribute("max_health")

	if type(v) == "number" and v * 0 == 0 then
		return v
	end

	return 1
end

local function rivet_Foe_mood(i: Instance): any
	local v = i:GetAttribute("mood")
	local c = if type(v) == "string" then table.find(rivet_names_Mood, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Spawns_kind(i: Instance): any
	local v = i:GetAttribute("kind")
	local c = if type(v) == "string" then table.find(rivet_names_Kind, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
end

local function rivet_Spawns_count(i: Instance): any
	local v = i:GetAttribute("count")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 4
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local Effect_FullHeal = table.freeze({"FullHeal"})
local Effect_Gold = table.freeze({"Gold"})
local Effect_Rename = table.freeze({"Rename"})
local Effect_Lore = table.freeze({"Lore"})
local Effect_Megaphone = table.freeze({"Megaphone"})
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_pick_up = Instance.new("RemoteEvent")
remote_pick_up.Name = "pick_up"
remote_pick_up.Parent = rivet_remotes
local remote_yours = Instance.new("RemoteEvent")
remote_yours.Name = "yours"
remote_yours.Parent = rivet_remotes
local remote_raise = Instance.new("RemoteEvent")
remote_raise.Name = "raise"
remote_raise.Parent = rivet_remotes
local remote_equip = Instance.new("RemoteEvent")
remote_equip.Name = "equip"
remote_equip.Parent = rivet_remotes
local remote_unequip = Instance.new("RemoteEvent")
remote_unequip.Name = "unequip"
remote_unequip.Parent = rivet_remotes
local remote_use_item = Instance.new("RemoteEvent")
remote_use_item.Name = "use_item"
remote_use_item.Parent = rivet_remotes
local remote_drop_item = Instance.new("RemoteEvent")
remote_drop_item.Name = "drop_item"
remote_drop_item.Parent = rivet_remotes
local remote_go_home = Instance.new("RemoteEvent")
remote_go_home.Name = "go_home"
remote_go_home.Parent = rivet_remotes
local remote_leveled = Instance.new("RemoteEvent")
remote_leveled.Name = "leveled"
remote_leveled.Parent = rivet_remotes
local remote_said = Instance.new("RemoteEvent")
remote_said.Name = "said"
remote_said.Parent = rivet_remotes
local remote_struck = Instance.new("RemoteEvent")
remote_struck.Name = "struck"
remote_struck.Parent = rivet_remotes
local remote_jumped = Instance.new("RemoteEvent")
remote_jumped.Name = "jumped"
remote_jumped.Parent = rivet_remotes
local remote_buy = Instance.new("RemoteEvent")
remote_buy.Name = "buy"
remote_buy.Parent = rivet_remotes
local remote_sell = Instance.new("RemoteEvent")
remote_sell.Name = "sell"
remote_sell.Parent = rivet_remotes
local remote_cast_seen = Instance.new("RemoteEvent")
remote_cast_seen.Name = "cast_seen"
remote_cast_seen.Parent = rivet_remotes
local rivet_reply = Instance.new("RemoteEvent")
rivet_reply.Name = "rivet reply"
rivet_reply.Parent = rivet_remotes
local remote_input_Fight_attack = Instance.new("RemoteEvent")
remote_input_Fight_attack.Name = "input Fight.attack"
remote_input_Fight_attack.Parent = rivet_remotes
local remote_input_Move_run = Instance.new("RemoteEvent")
remote_input_Move_run.Name = "input Move.run"
remote_input_Move_run.Parent = rivet_remotes
local remote_input_Cast_regenerate = Instance.new("RemoteEvent")
remote_input_Cast_regenerate.Name = "input Cast.regenerate"
remote_input_Cast_regenerate.Parent = rivet_remotes
local remote_input_Cast_slam = Instance.new("RemoteEvent")
remote_input_Cast_slam.Name = "input Cast.slam"
remote_input_Cast_slam.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function rivet_answer(player: Player, n: number, ok: boolean?, value: any?)
	if player.Parent ~= nil then
		rivet_reply:FireClient(player, n, ok, value)
	end
end

local function rivet_unanswered(player: Player, n: any)
	if type(n) == "number" then
		rivet_answer(player, n, false)
	end
end

local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)

	return function(player)
		local now = os.clock()
		local bucket = buckets[player]

		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end

		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now

		if calls < 1 then
			bucket[1] = calls
			return false
		end

		bucket[1] = calls - 1
		return true
	end
end

local remote_pick_up_limit = rivet_limit(10)
local remote_raise_limit = rivet_limit(8)
local remote_equip_limit = rivet_limit(8)
local remote_unequip_limit = rivet_limit(8)
local remote_use_item_limit = rivet_limit(4)
local remote_drop_item_limit = rivet_limit(4)
local remote_go_home_limit = rivet_limit(1)
local remote_jumped_limit = rivet_limit(4)
local remote_buy_limit = rivet_limit(6)
local remote_sell_limit = rivet_limit(6)
local remote_input_Fight_attack_limit = rivet_limit(12)
local remote_input_Cast_regenerate_limit = rivet_limit(4)
local remote_input_Cast_slam_limit = rivet_limit(4)
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	local out, room = buffer.create(256), 256

	@native local function grow(need: number)
		while room < need do
			room *= 2
		end

		local bigger = buffer.create(room)
		buffer.copy(bigger, 0, out)
		out = bigger
	end

	local function taken(at: number): buffer
		local b = buffer.create(at)
		buffer.copy(b, 0, out, 0, at)
		return b
	end

	-- A count: 7 bits a byte, low first, the high bit on all but the last.
	@native local function uint(b: buffer, at: number, n: number): number
		while n >= 128 do
			buffer.writeu8(b, at, n % 128 + 128)
			n //= 128
			at += 1
		end

		buffer.writeu8(b, at, n)
		return at + 1
	end

	-- The bytes a count takes.
	@native local function uintsize(n: number): number
		local size = 1

		while n >= 128 do
			n //= 128
			size += 1
		end

		return size
	end

	-- An int: zigzag, so a small negative int is small too, then as a count.
	-- Past 2^52 either way, eight bytes no count starts with, then the f64.
	@native local function int(at: number, n: number): number
		if n >= 0 then
			if n < 64 then
				buffer.writeu8(out, at, n + n)
				return at + 1
			elseif n < 4503599627370496 then
				return uint(out, at, n + n)
			end
		elseif n >= -64 then
			buffer.writeu8(out, at, -n - n - 1)
			return at + 1
		elseif n > -4503599627370496 then
			return uint(out, at, -n - n - 1)
		end

		buffer.writeu32(out, at, 0x80808080)
		buffer.writeu32(out, at + 4, 0x80808080)
		buffer.writef64(out, at + 8, n)
		return at + 16
	end

	@native local function str(at: number, s: string): number
		local n = #s

		if at + n + 8 > room then
			grow(at + n + 8)
		end

		at = uint(out, at, n)
		buffer.writestring(out, at, s, n)
		return at + n
	end

	-- A count at `at`, and where the next value starts; nil past the end, or
	-- when all eight bytes go on.
	@native local function readuint(b: buffer, at: number, len: number): (number?, number)
		local n, scale = 0, 1

		for i = at, math.min(at + 7, len - 1) do
			local c = buffer.readu8(b, i)

			if c < 128 then
				return n + c * scale, i + 1
			end

			n += (c - 128) * scale
			scale *= 128
		end

		return nil, at
	end

	@native local function readint(b: buffer, at: number, len: number): (number?, number)
		if at < len then
			local c = buffer.readu8(b, at)

			if c < 128 then
				return if c % 2 == 0 then c // 2 else -(c + 1) // 2, at + 1
			end
		end

		local z, after = readuint(b, at, len)

		if z ~= nil then
			return if z % 2 == 0 then z // 2 else -(z + 1) // 2, after
		end

		if at + 16 <= len and buffer.readu32(b, at) == 0x80808080 and buffer.readu32(b, at + 4) == 0x80808080 then
			local n = buffer.readf64(b, at + 8)

			if n // 1 == n and n * 0 == 0 then
				return n, at + 16
			end
		end

		return nil, at
	end

	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.raise(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 13 then
			return false
		end

		return true, a1
	end

	function rivet_unpack.equip(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_unpack.unequip(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		if buffer.len(b) ~= 1 then
			return false
		end

		local at = 0
		local a1 = buffer.readu8(b, at)

		if a1 > 5 then
			return false
		end

		return true, a1
	end

	function rivet_unpack.use_item(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_unpack.drop_item(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end

	function rivet_pack.leveled(a1, a2)
		local at = 0
		local x, xn = {}, 0
		xn += 1
		x[xn] = a1
		at = int(at, a2)
		return taken(at), x
	end

	function rivet_unpack.buy(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0

		if at + 1 > len then
			return false
		end

		local a1 = buffer.readu8(b, at)

		if a1 > 50 then
			return false
		end

		at += 1
		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	function rivet_unpack.sell(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		local a2
		a2, at = readint(b, at, len)

		if a2 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1, a2
	end

	function rivet_pack.cast_seen(a1, a2, a3)
		local out, at = buffer.create(21), 0
		buffer.writeu8(out, at, a1)
		buffer.writef32(out, at + 1, a2.X)
		buffer.writef32(out, at + 5, a2.Y)
		buffer.writef32(out, at + 9, a2.Z)
		buffer.writef64(out, at + 13, a3)
		return out
	end
end

local function rivet_heard(actions: { any })
	local heard = { states = {}, actions = actions }

	local function event()
		local list = {}

		local e = {}

		function e.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		function e.fire(...)
			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], ...)
				end
			end
		end

		return e
	end

	local rest = { Bool = false, Aim = false, Direction1D = 0, Direction2D = Vector2.zero }

	-- Where a client says its player aimed: a finite point, and a part or
	-- nothing; the press is dropped otherwise.
	local function aimed(at, part)
		if typeof(at) ~= "Vector3" or (at.X + at.Y + at.Z) * 0 ~= 0 then
			return nil
		elseif part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
			return nil
		end

		return { at = at, part = part }
	end

	local function fresh()
		local t = {}

		for _, a in actions do
			if a[3] == "changes" then
				t[a[1]] = rest[a[2]]
			end
		end

		return t
	end

	-- A player whose client sent nothing yet holds every action at rest.
	function heard.of(player)
		return heard.states[player] or fresh()
	end

	local calls = {}

	-- At most 60 calls a second from one player over the whole struct, and
	-- as many as an action's own limit lets through.
	local function allowed(player, limit): boolean
		local now = os.clock()

		local c = calls[player]

		if c == nil or now - c[1] >= 1 then
			c = { now, 0 }
			calls[player] = c
		end

		c[2] += 1
		return c[2] <= 60 and (limit == nil or limit(player))
	end

	-- A press or release goes among the last calls the server heard, which
	-- a stop names: `n` is its event's number there, `aim` where it aimed.
	local function noted(player, n, aim)
		local r = rivet_ring
		rivet_ring, r[2], r[3], r[4] = r[1], player, rivet_stamp + n, aim
	end

	for _, a in actions do
		local n, kind, hears, remote, limit, pressed, released = a[1], a[2], a[3], a[4], a[5], a[6], a[7]

		if remote == nil then
			continue
		end

		local s = { Pressed = event(), Released = event(), StateChanged = event() }

		heard[n] = s

		if hears == "presses" and kind == "Aim" then
			remote.OnServerEvent:Connect(function(player, at, part)
				local aim = aimed(at, part)

				if allowed(player, limit) and aim ~= nil then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
				end
			end)

			continue
		elseif hears == "presses" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, pressed)
					s.Pressed.fire(player)
				end
			end)

			continue
		elseif hears == "releases" then
			remote.OnServerEvent:Connect(function(player)
				if allowed(player, limit) then
					noted(player, released)
					s.Released.fire(player)
				end
			end)

			continue
		end

		remote.OnServerEvent:Connect(function(player, v, at, part)
			local aim = nil

			if not allowed(player) then
				return
			elseif kind == "Bool" or kind == "Aim" then
				if type(v) ~= "boolean" then
					return
				elseif kind == "Aim" and v then
					aim = aimed(at, part)

					if aim == nil then
						return
					end
				end
			elseif kind == "Direction1D" then
				if type(v) ~= "number" or not (v >= -1 and v <= 1) then
					return
				end
			elseif typeof(v) ~= "Vector2" or not (math.abs(v.X) <= 1 and math.abs(v.Y) <= 1) then
				return
			end

			local state = heard.states[player]

			if state == nil then
				state = fresh()
				heard.states[player] = state
			end

			if state[n] == v or (v == true and limit ~= nil and not limit(player)) then
				return
			end

			state[n] = v

			if kind == "Bool" or kind == "Aim" then
				if v then
					noted(player, pressed, aim)
					s.Pressed.fire(player, aim)
				else
					noted(player, released)
					s.Released.fire(player)
				end
			end

			s.StateChanged.fire(player, v)
		end)
	end

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		heard.states[player] = nil
		calls[player] = nil
	end)

	return heard
end

local input_Fight = rivet_heard({
	{ "attack", "Aim", "presses", remote_input_Fight_attack, remote_input_Fight_attack_limit, 11 },
})

local input_Move = rivet_heard({
	{ "run", "Bool", "changes", remote_input_Move_run, nil, 12, 13 },
})

local input_Cast = rivet_heard({
	{ "regenerate", "Bool", "presses", remote_input_Cast_regenerate, remote_input_Cast_regenerate_limit, 15 },
	{ "slam", "Bool", "presses", remote_input_Cast_slam, remote_input_Cast_slam_limit, 16 },
})

rivet_said[11] = {"Fight.attack.Pressed", false, "a"}
rivet_said[12] = {"Move.run.Pressed", false}
rivet_said[13] = {"Move.run.Released", false}
rivet_said[14] = {"Move.run.StateChanged", false, "v"}
rivet_said[15] = {"Cast.regenerate.Pressed", false}
rivet_said[16] = {"Cast.slam.Pressed", false}

local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Cheers = {
	level_up = { name = "level_up", class = "Sound", id = "rbxassetid://2066645345", props = { Volume = 0.7, RollOffMaxDistance = 500 } },
}

local asset_Swings = {
	slash = { name = "slash", class = "Sound", id = "rbxasset://sounds/swordslash.wav", props = { Volume = 0.6, RollOffMaxDistance = 60 } },
}

-- How a data store keeps each kind of value: JSON, so a Vector3 is three
-- numbers and an enum's case is its name. A value that does not fit its
-- shape gives false.
local function rivet_decode(shape: any, raw: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" then
			return type(raw) == "number" and raw // 1 == raw and raw * 0 == 0, raw
		elseif shape == "number" then
			return type(raw) == "number" and raw * 0 == 0, raw
		elseif shape == "string" then
			return type(raw) == "string" and utf8.len(raw) ~= nil, raw
		elseif shape == "bool" then
			return type(raw) == "boolean", raw
		end

		local count = if shape == "CFrame" then 12 else 3

		if type(raw) ~= "table" or #raw ~= count then
			return false, nil
		end

		for i = 1, count do
			local n = raw[i]

			if type(n) ~= "number" or n * 0 ~= 0 then
				return false, nil
			end
		end

		if shape == "Vector3" then
			return true, Vector3.new(raw[1], raw[2], raw[3])
		elseif shape == "Color3" then
			return true, Color3.new(raw[1], raw[2], raw[3])
		end

		return true, CFrame.new(table.unpack(raw))
	end

	if shape.cases then
		-- A case is kept by its name, and is its place from 0 in Luau.
		local at = if type(raw) == "string" then table.find(shape.cases, raw) else nil
		return at ~= nil, if at then at - 1 else nil
	elseif shape.maybe then
		if raw == nil then
			return true, nil
		end

		return rivet_decode(shape.maybe, raw)
	elseif type(raw) ~= "table" then
		return false, nil
	elseif shape.list then
		-- An item that does not fit is left out.
		local out = {}

		for _, item in ipairs(raw) do
			local fits, value = rivet_decode(shape.list, item)

			if fits and value ~= nil then
				table.insert(out, value)
			end
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in raw do
			local key_fits, key = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			local fits, value = rivet_decode(shape.map, item)

			if key_fits and fits and value ~= nil then
				out[key] = value
			end
		end

		return true, out
	elseif shape.set then
		-- Kept as a map to true. A map to bools an older save kept holds the
		-- keys set to true, and a list holds its items.
		local out = {}

		for k, item in raw do
			local fits, value

			if item == true then
				fits, value = rivet_decode(shape.key, if shape.key == "int" then tonumber(k) else k)
			elseif item ~= false then
				fits, value = rivet_decode(shape.key, item)
			end

			if fits and value ~= nil then
				out[value] = true
			end
		end

		return true, out
	end

	-- A struct: a field that does not fit takes its default, and a struct
	-- missing a field with none does not fit.
	local out = {}

	for _, field in shape.fields do
		local v = raw[field[1]]

		if v == nil and field[4] ~= nil then
			v = raw[field[4]]
		end

		local fits, value = rivet_decode(field[2], v)

		if fits then
			out[field[1]] = value
		elseif field[3] ~= nil then
			out[field[1]] = field[3]()
		else
			return false, nil
		end
	end

	return true, out
end

-- The JSON a data store keeps for a value. A number that is NaN or infinite,
-- or a string that is not UTF-8, gives false: the save leaves it out.
local function rivet_encode(shape: any, v: any): (boolean, any)
	if type(shape) == "string" then
		if shape == "int" or shape == "number" then
			return v * 0 == 0, v
		elseif shape == "string" then
			return utf8.len(v) ~= nil, v
		elseif shape == "bool" then
			return true, v
		end

		local out = if shape == "Vector3" then { v.X, v.Y, v.Z }
			elseif shape == "Color3" then { v.R, v.G, v.B }
			else { v:GetComponents() }

		for _, n in out do
			if n * 0 ~= 0 then
				return false, nil
			end
		end

		return true, out
	end

	if shape.cases then
		return true, shape.cases[v + 1]
	elseif shape.maybe then
		if v == nil then
			return true, nil
		end

		return rivet_encode(shape.maybe, v)
	elseif shape.list then
		local out = {}

		for _, item in v do
			local fits, value = rivet_encode(shape.list, item)

			if not fits then
				return false, nil
			end

			table.insert(out, value)
		end

		return true, out
	elseif shape.map then
		local out = {}

		for k, item in v do
			local fits, value = rivet_encode(shape.map, item)

			if not fits or (shape.key == "string" and utf8.len(k) == nil) then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = value
		end

		return true, out
	elseif shape.set then
		local out = {}

		for k in v do
			if shape.key == "string" and utf8.len(k) == nil then
				return false, nil
			end

			out[if type(shape.key) == "table" then shape.key.cases[k + 1] else tostring(k)] = true
		end

		return true, out
	end

	local out = {}

	for _, field in shape.fields do
		local fits, value = rivet_encode(field[2], v[field[1]])

		if not fits then
			return false, nil
		end

		out[field[1]] = value
	end

	return true, out
end

local rivet_sending = false
local rivet_changed = {}

-- Each marked record goes to its player: only the fields that differ from
-- what that player was sent last, and the names of optional fields now nil
-- under "-nil", a key no field can have. Nothing goes when nothing differs.
local function rivet_send()
	rivet_sending = false

	for saved in rivet_changed do
		local all = saved.changed_all
		saved.changed_all = false

		for player, record in saved.saves do
			if all or saved.changed[record] then
				local last = saved.sent[record]
				local first = last == nil

				if first then
					last = {}
					saved.sent[record] = last
				end

				local out, any = {}, first

				for _, field in saved.fields do
					local name = field[1]
					local v = record[name]

					if v == nil then
						if last[name] ~= nil then
							last[name] = nil
							out["-nil"] = out["-nil"] or {}
							table.insert(out["-nil"], name)
							any = true
						end
					else
						local fits, value = rivet_encode(field[2], v)

						if fits and (first or not rivet_same(last[name], value)) then
							out[name] = value
							last[name] = value
							any = true
						end
					end
				end

				if any then
					saved.remote:FireClient(player, out)
				end
			end
		end

		table.clear(saved.changed)
	end

	table.clear(rivet_changed)
end

local function rivet_dirty(saved: any, record: any?)
	if saved.remote == nil then
		return
	end

	if record == nil then
		saved.changed_all = true
	else
		saved.changed[record] = true
	end

	rivet_changed[saved] = true

	if not rivet_sending then
		rivet_sending = true
		task.defer(rivet_send)
	end
end

-- Each struct a client reads as `.mine` has a RemoteEvent, by its name, in
-- one Folder.
local rivet_mirrors = nil

local function rivet_mirror_remote(name: string): RemoteEvent
	if rivet_mirrors == nil then
		rivet_mirrors = Instance.new("Folder")
		rivet_mirrors.Name = "RivetSaved"
		rivet_mirrors.Parent = game:GetService("ReplicatedStorage")
	end

	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = rivet_mirrors
	return remote
end

local function rivet_mirror_kind(kind: any, name: string, fields: { any })
	kind.fields = fields
	kind.saves = kind.of
	kind.changed = {}
	kind.sent = setmetatable({}, { __mode = "k" })
	kind.changed_all = false
	kind.remote = rivet_mirror_remote(name)

	kind.added:Connect(function(_, record)
		rivet_dirty(kind, record)
	end)
end

local function rivet_saved(name: string, fresh: () -> any, fields: { any }, mirror: any, touched: (() -> ())?)
	local handlers = {}

	return {
		name = name,
		-- Its data store: its name, or the old name `@was` gives.
		store = name,
		fresh = fresh,
		fields = fields,
		mirror = mirror,
		touched = touched,
		changed = {},
		sent = setmetatable({}, { __mode = "k" }),
		changed_all = false,
		saves = {},
		sessions = {},
		handlers = handlers,
		loaded = {
			Connect = function(_, f)
				table.insert(handlers, f)

				return {
					Disconnect = function()
						local i = table.find(handlers, f)

						if i ~= nil then
							table.remove(handlers, i)
						end
					end,
				}
			end,
		},
	}
end

local function rivet_saved_start(kinds: { any }, products: { [number]: { any } }?, play: any?)
	local Players = game:GetService("Players")
	local DataStoreService = game:GetService("DataStoreService")
	local HttpService = game:GetService("HttpService")

	-- A join waits this long for another server to let go of a player's
	-- save, then takes it; a lock no save has touched for STALE is taken at
	-- once. Each save is written every EVERY seconds, which keeps its lock.
	local WAIT, STALE, EVERY = 30, 180, 60

	-- Codes that no retry can mend: a bad request, Studio without API access,
	-- a server shutting down, bad metadata.
	local final = {
		[101] = true, [102] = true, [103] = true, [104] = true, [105] = true, [106] = true,
		[107] = true, [401] = true, [402] = true, [403] = true, [509] = true, [511] = true,
		[512] = true, [513] = true,
	}

	-- Four tries, about 1, 2 and 4 seconds apart, each with up to a second
	-- more at random so servers don't retry together.
	-- In a test, `crash(after_writes: n)` stops this server just after its
	-- next n writes: each thread that asked for a request before then never
	-- hears back, nothing more is written, and the locks stay. Players who
	-- join again come to what is in effect a new server.
	local crash = { epoch = 0, writes = nil, sessions = setmetatable({}, { __mode = "k" }) }

	local function hang()
		while true do
			task.wait(3600)
		end
	end

	local function attempt(f, at: number)
		if at ~= crash.epoch then
			hang()
		end

		local err

		for try = 1, 4 do
			local ok, result = pcall(f)

			if at ~= crash.epoch then
				hang()
			end

			if ok then
				return true, result
			end

			err = result
			local text = tostring(err)
			local code = tonumber(string.match(text, "^(%d%d%d):"))

			if (code ~= nil and final[code]) or string.find(text, "403", 1, true) or string.find(text, "publish", 1, true) then
				break
			end

			if try < 4 then
				task.wait(2 ^ (try - 1) + math.random())
			end
		end

		return false, err
	end

	-- In Studio every store is opened under the scope "studio", so a
	-- playtest never loads, locks or writes a live player's save.
	local studio = game:GetService("RunService"):IsStudio()

	local function open(name: string): DataStore
		if studio then
			return DataStoreService:GetDataStore(name, "studio")
		end

		return DataStoreService:GetDataStore(name)
	end

	local stores = {}

	local function store(saved)
		local s = stores[saved]

		if s == nil then
			if game.PlaceId == 0 then
				error("this place is not published, so it has no data stores", 0)
			end

			s = open(saved.store)
			stores[saved] = s
		end

		return s
	end

	local trades = nil

	local function trade_store()
		if trades == nil then
			trades = open("RivetTrades")
		end

		return trades
	end

	-- Studio without access to data stores says so once, not for each save
	-- of each player.
	local told = false

	local function not_loaded(saved, player, err)
		local text = tostring(err)

		if studio and (string.find(text, "403", 1, true) or string.find(text, "publish", 1, true)) then
			if not told then
				told = true

				if string.find(text, "publish", 1, true) then
					warn("This place is not published, so it has no data stores: saves start fresh and are not kept")
				else
					warn("Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept")
				end
			end

			return
		end

		warn(`{saved.name} for {player.Name} did not load, so it starts fresh and is not saved: {err}`)
	end

	local function wrote(_: number) end

	-- One write, with the lock checked inside the same UpdateAsync: if
	-- another server has taken the save, nothing is written and this server
	-- stops saving it. Keys the struct doesn't know are kept, so an older
	-- server never erases what a newer one added.
	local function write(saved, player, session)
		local record = session.record
		local last = session.final
		local lost, left_out = false, 0

		local ok, err = attempt(function()
			store(saved):UpdateAsync("player_" .. player.UserId, function(data, info)
				local meta = if info then info:GetMetadata() else {}

				if meta.rivet_lock ~= session.lock then
					lost = true
					return nil
				end

				lost, left_out = false, 0
				local out = if type(data) == "table" then data else {}

				-- A trade not yet marked in RivetTrades is written as if it
				-- hadn't happened; once marked, with what it changed as it
				-- was before, which a load reads unless the trade is done.
				local trade = session.trade
				local hide = trade ~= nil and not trade.marked

				for _, field in saved.fields do
					local v = record[field[1]]

					if hide and trade.changed[field[1]] then
						out[field[1]] = trade.before[field[1]]
					elseif v == nil then
						out[field[1]] = nil
					else
						local fits, value = rivet_encode(field[2], v)

						if fits then
							out[field[1]] = value
						else
							left_out += 1
						end
					end

					if field[4] ~= nil then
						out[field[4]] = nil
					end
				end

				-- The purchases given, newest last, so none is given twice.
				out.rivet_receipts = if #session.bought > 0 then table.clone(session.bought) else nil

				out.rivet_trade = if trade ~= nil and trade.marked
					then { id = trade.id, before = trade.before, cleared = trade.cleared }
					else nil

				if last then
					meta.rivet_lock = nil
				end

				return out, { player.UserId }, meta
			end)
		end, session.epoch)

		if ok and not lost then
			wrote(session.epoch)
		end

		session.ok = ok and not lost

		if lost then
			session.live = false
			warn(`{saved.name} for {player.Name} was taken by another server, so this one stops saving it`)
		elseif not ok then
			warn(`{saved.name} for {player.Name} was not saved: {err}`)
		else
			if last then
				session.live = false
			end

			if left_out > 0 then
				warn(`{saved.name} for {player.Name}: a value was NaN, infinite or not UTF-8, so its field keeps what was saved before`)
			end
		end
	end

	-- Saves of one player's record run one at a time, in order; a save asked
	-- for while one runs is one more write after it, of the latest record.
	local busy = 0

	local function save(saved, player, session, last)
		if not session.live then
			return
		end

		if last then
			-- A trade under way ends first, so the last save holds its end.
			while session.trade ~= nil and session.live do
				task.wait()
			end

			if not session.live then
				return
			end

			session.final = true
		end

		if session.busy then
			session.again = true
			return
		end

		session.busy = true
		busy += 1

		repeat
			session.again = false
			write(saved, player, session)
		until not session.again or not session.live

		session.busy = false
		busy -= 1
	end

	-- A save written now, after any already running, with what the record
	-- holds now: whether it was written.
	local function save_now(saved, player, session)
		session.ok = false
		save(saved, player, session, false)

		while session.busy do
			task.wait()
		end

		return session.ok and session.live
	end

	local function load(saved, player)
		local key = "player_" .. player.UserId
		local lock = HttpService:GenerateGUID(false)
		local started = os.clock()
		local at = crash.epoch
		local ok, err, blocked, taken, raw

		while true do
			ok, err = attempt(function()
				store(saved):UpdateAsync(key, function(data, info)
					local meta = if info then info:GetMetadata() else {}
					local held = meta.rivet_lock
					blocked, taken = false, false

					if held ~= nil and held ~= lock then
						if DateTime.now().UnixTimestampMillis - info.UpdatedTime < STALE * 1000
							and os.clock() - started < WAIT

						then
							blocked = true
							return nil
						end

						taken = true
					end

					raw = data
					meta.rivet_lock = lock
					return (if data == nil then {} else data), { player.UserId }, meta
				end)
			end, at)

			if ok and not blocked then
				wrote(at)
			end

			if not ok or not blocked or player.Parent == nil then
				break
			end

			task.wait(3)
		end

		ok = ok and not blocked

		-- A save that holds a trade: done, or still pending and undone now,
		-- so the server that started it can't finish it after this one read.
		local held = if ok and type(raw) == "table" then raw.rivet_trade else nil

		if type(held) == "table" and type(held.id) == "string" then
			local status, changed = nil, false

			ok, err = attempt(function()
				trade_store():UpdateAsync(held.id, function(old)
					status, changed = old, false

					if old == "pending" then
						status, changed = "undone", true
						return "undone"
					end

					return nil
				end)
			end, at)

			if ok and changed then
				wrote(at)
			end

			if ok and status == "undone" then
				if type(held.before) == "table" then
					for name, v in held.before do
						raw[name] = v
					end
				end

				if type(held.cleared) == "table" then
					for _, name in held.cleared do
						raw[name] = nil
					end
				end
			end
		end

		if ok and taken then
			warn(`{saved.name} for {player.Name} was still open on another server, and is taken over`)
		end

		local record = saved.fresh()

		local session = {
			lock = lock, record = record, live = ok, busy = false, again = false, final = false,
			ok = false, receipts = {}, bought = {}, trade = nil, epoch = at,
		}

		crash.sessions[session] = true

		if ok then
			if type(raw) == "table" and type(raw.rivet_receipts) == "table" then
				for _, id in raw.rivet_receipts do
					if type(id) == "string" and not session.receipts[id] then
						session.receipts[id] = true
						table.insert(session.bought, id)
					end
				end
			end

			if type(raw) == "table" then
				for _, field in saved.fields do
					local v = raw[field[1]]

					if v == nil and field[4] ~= nil then
						v = raw[field[4]]
					end

					if v ~= nil then
						local fits, value = rivet_decode(field[2], v)

						if fits then
							record[field[1]] = value
						end
					end
				end
			end
		elseif player.Parent ~= nil then
			not_loaded(saved, player, err)
		end

		if player.Parent == nil then
			-- Left while it loaded: let go of the lock.
			save(saved, player, session, true)
			return
		end

		saved.saves[player] = record
		saved.sessions[player] = session

		if saved.mirror then
			saved.mirror(saved, record)
		end

		for _, f in saved.handlers do
			task.spawn(f, player, record)
		end

		-- Each player's first save comes at a random time in the period, so
		-- servers that start together don't all write together.
		task.wait(math.random() * EVERY)

		while session.live and not session.final do
			save(saved, player, session, false)
			task.wait(EVERY)
		end
	end

	local function join(player)
		for _, saved in kinds do
			task.spawn(load, saved, player)
		end
	end

	Players.PlayerAdded:Connect(join)

	-- A purchase of a product: given once, in the player's save, which is
	-- written before Roblox hears it was given. If anything fails, Roblox
	-- is told it is not given yet, and asks again later, on this server or
	-- the next one the player joins.
	if products ~= nil then
		local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

		game:GetService("MarketplaceService").ProcessReceipt = function(info)
			local product = products[info.ProductId]

			if product == nil then
				warn(`a purchase of product {info.ProductId}, which this game doesn't sell, waits`)
				return NOT_YET
			end

			local saved, give = product[1], product[3]
			local player = Players:GetPlayerByUserId(info.PlayerId)

			-- Bought outside the game, it comes as they join: wait for their save.
			local started = os.clock()

			while player ~= nil and player.Parent ~= nil and saved.sessions[player] == nil and os.clock() - started < 60 do
				task.wait(0.5)
			end

			local session = if player ~= nil then saved.sessions[player] else nil

			if session == nil or not session.live then
				return NOT_YET
			end

			local id = tostring(info.PurchaseId)

			if not session.receipts[id] then
				local given, err = pcall(give, player, saved.saves[player])

				if not given then
					task.spawn(error, err, 0)
					return NOT_YET
				end

				session.receipts[id] = true
				table.insert(session.bought, id)

				if #session.bought > 100 then
					session.receipts[table.remove(session.bought, 1)] = nil
				end
			end

			if save_now(saved, player, session) then
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end

			return NOT_YET
		end
	end

	for _, player in Players:GetPlayers() do
		join(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, saved in kinds do
			local session = saved.sessions[player]
			saved.saves[player] = nil
			saved.sessions[player] = nil

			if session ~= nil then
				task.spawn(save, saved, player, session, true)
			end
		end
	end)

	-- Roblox says this server will restart, for an update or for its own
	-- maintenance, usually some minutes ahead: every save is written at
	-- once, and keeps its lock, since the players are still here.
	game.ServerRestartScheduled:Connect(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, false)
			end
		end
	end)

	game:BindToClose(function()
		for _, saved in kinds do
			for player, session in saved.sessions do
				task.spawn(save, saved, player, session, true)
			end
		end

		local started = os.clock()

		while busy > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

local rivet_shape_Stats = {}
local rivet_shape_Stack = {}

local function _1()
	return 1
end

local function _2()
	return 0
end

local function _3()
	return 0
end

local function _4()
	return 0
end

local function _5()
	return 0
end

local function _6()
	return 0
end

local function _7()
	return 0
end

local function _8()
	return 20
end

local function _9()
	return 5
end

local function _10()
	return 0.74
end

local function _11()
	return 1.035
end

local function _12()
	return 0
end

local function _13()
	return 0
end

local function _14()
	return 0
end

local function _15()
	return 75
end

local function _16()
	return 18
end

local function _17()
	return 3
end

local function _18()
	return 1
end

local function _19()
	return 1
end

local function _20()
	return 1
end

local function _21()
	return 1
end

local function _22()
	return 1
end

rivet_shape_Stats.fields = {
	{"level", "int", _1},
	{"str", "number", _2},
	{"int", "number", _3},
	{"dex", "number", _4},
	{"vit", "number", _5},
	{"damage", "number", _6},
	{"defense", "number", _7},
	{"max_health", "int", _8},
	{"max_mana", "int", _9},
	{"health_regen", "number", _10},
	{"mana_regen", "number", _11},
	{"attack_speed", "number", _12},
	{"critical_chance", "number", _13},
	{"block_chance", "number", _14},
	{"jump", "number", _15},
	{"walk_speed", "number", _16},
	{"stamina", "number", _17},
	{"luck", "number", _18},
	{"greed", "number", _19},
	{"wisdom", "number", _20},
	{"woodcutting", "number", _21},
	{"mining", "number", _22},
}

local function _23()
	return 1
end

rivet_shape_Stack.fields = {
	{"item", {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}, nil},
	{"count", "int", _23},
}

local Hero = rivet_saved("Hero", function()
	return {level = 1, exp = 0, gold = 10, points = {}, bag = {}, gear = {[0] = 40}, last_spot = nil}
end, {
	{"level", "int", nil},
	{"exp", "number", nil},
	{"gold", "int", nil},
	{"points", {key = {cases = {"Str", "Int", "Dex", "Vit", "Damage", "Defense", "MaxHealth", "MaxMana", "CriticalStrikeChance", "Jump", "Stamina", "Woodcutting", "Mining", "Luck"}}, map = "int"}, nil},
	{"bag", {list = rivet_shape_Stack}, nil},
	{"gear", {key = {cases = {"Weapon", "Head", "Upper", "Lower", "Offhand", "Ammo"}}, map = {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}}, nil},
	{"last_spot", {maybe = "Vector3"}, nil},
}, rivet_dirty)

Hero.remote = rivet_mirror_remote("Hero")
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Vitals = rivet_per_player(function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false, fought = workspace:GetServerTimeNow() - 60, used = workspace:GetServerTimeNow() - 60, swung = workspace:GetServerTimeNow() - 60, food = {}, health_pool = 0, mana_pool = 0, placed = false, stamina = 3, running = false, tired = false, still = false, jumped = workspace:GetServerTimeNow() - 60}
end, { "stats", "mana", "fallen", "fought", "used", "swung", "food", "health_pool", "mana_pool", "placed", "stamina", "running", "tired", "still", "jumped" })

rivet_mirror_kind(Vitals, "Vitals", {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
	{"stamina", "number", nil},
	{"tired", "bool", nil},
})

local Casting = rivet_per_player(function()
	return {cooling = {}, busy = false}
end, { "cooling", "busy" })

rivet_mirror_kind(Casting, "Casting", {
	{"cooling", {key = {cases = {"Regeneration", "GroundSlam"}}, set = true}, nil},
})

rivet_per_player_start()

function rivet_top.rivet_show_Slot(value: number)
	if value == 0 then
		return "Weapon"
	elseif value == 1 then
		return "Head"
	elseif value == 2 then
		return "Upper"
	elseif value == 3 then
		return "Lower"
	elseif value == 4 then
		return "Offhand"
	else
		return "Ammo"
	end
end

function rivet_top.Effect_usable(self: {any})
	local _24 = self[1]

	if _24 == "Heal" or _24 == "FullHeal" or _24 == "Feast" or _24 == "Poison" or _24 == "Rune" then
		return true
	else
		return false
	end
end

@native function rivet_top.Item_info(self: number)
	if self == 0 then
		return {name = "Basic Armor DEF Scroll (100%)", about = "A magical scroll that has the ability to increase an armor's defense.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 2, 1}, buy = 12000, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 1 then
		return {name = "Basic Headgear Scroll (100%)", about = "A magical scroll that has the ability to increase a headgear's stats.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 1, 1}, buy = 10000, sell = 700, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 2 then
		return {name = "Basic Weapon ATK Scroll (100%)", about = "A magical scroll that has the ability to increase a weapon's attack power.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 0, 1}, buy = 15000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 3 then
		return {name = "Red RedApple", about = "A crisp red_apple fresh from the tree.", icon = "rbxassetid://4574376530", effect = {"Heal", 30, 0}, stack = 44, buy = 200, sell = 50, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 4 then
		return {name = "Arrow", about = "For shooting things.", icon = "rbxassetid://2744225103", slot = 5, gear = 9, stack = 999, buy = 10, sell = 3, rarity = 0, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 5 then
		return {name = "Chicken Egg", about = "Makes for a great breakfast.", icon = "rbxassetid://4635646183", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 6 then
		return {name = "Chicken Feather", about = "Plucked fresh from the source.", icon = "rbxassetid://4635643200", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 7 then
		return {name = "Chicken Leg", about = "A rare treat.", icon = "rbxassetid://5048073993", effect = {"Heal", 30, 0}, stack = 16, buy = 1000, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 8 then
		return {name = "Mushcoin", about = "The main currency of Vesteria", icon = "rbxassetid://2535600080", effect = Effect_Gold, stack = 99, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, buy = 0, sell = 0}
	elseif self == 9 then
		return {name = "Copper Axe", about = "A smelted bronze axe with a smoothed frame.", icon = "rbxassetid://5344159593", slot = 0, gear = 4, min_level = 5, damage = 6, bonus = {[11] = 7}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 10 then
		return {name = "Copper Ore", about = "An ore of shiny copper that is used in many recipes.", icon = "rbxassetid://5429389124", stack = 99, buy = 2500, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 11 then
		return {name = "Copper Pickaxe", about = "A smelted bronze pickaxe with a smoothed frame.", icon = "rbxassetid://5344159326", slot = 0, gear = 5, min_level = 5, damage = 6, bonus = {[12] = 7}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 12 then
		return {name = "Copper Sword", about = "A large sword forged from copper. It's not the strongest, but at least it's not falling apart.", icon = "rbxassetid://2528903917", slot = 0, gear = 0, min_level = 7, damage = 9, attack_speed = 3, buy = 2000, sell = 1000, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 13 then
		return {name = "Fresh Fish", about = "A tasty freshly-caught fish that restores 100 HP & MP.", icon = "rbxassetid://2528901664", effect = {"Heal", 100, 100}, stack = 99, buy = 300, sell = 80, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 14 then
		return {name = "Frying Pan", about = "You have to break a few eggs to make an omelette.", icon = "rbxassetid://4906325480", slot = 0, gear = 0, min_level = 6, damage = 7, attack_speed = 3, buy = 1300, sell = 400, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 15 then
		return {name = "Red Potion", about = "A vibrant potion", icon = "rbxassetid://2528902180", effect = {"Heal", 25, 0}, stack = 32, buy = 50, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 16 then
		return {name = "Hog Headdress", about = "Some hunters like to wear the remains of their enemies for good luck.", rarity = 1, icon = "rbxassetid://4899219006", slot = 1, gear = 7, min_level = 15, bonus = {[6] = 10, [13] = 1}, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, buy = 0, sell = 0}
	elseif self == 17 then
		return {name = "Hog Meat", about = "Mmm, fresh hog. Restores 70 HP and boosts Attack for 3 minutes.", icon = "rbxassetid://3164395419", effect = {"Feast", 70, 4, 5, 180}, stack = 32, buy = 2000, sell = 200, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 18 then
		return {name = "Hog Tusk Dagger", about = "Not in a hog's face, but still used for stabbing.", rarity = 1, icon = "rbxassetid://4899155150", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.07}, buy = 800, sell = 160, upgrade = {}, effect = nil, stack = 1}
	elseif self == 19 then
		return {name = "Iron Ore", about = "Rock rich in iron. Somehow the exposed metal hasn't rusted.", icon = "rbxassetid://4849612961", stack = 99, buy = 150, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 20 then
		return {name = "Ink & Quill", about = "Add a line of custom lore description to your equipment.", rarity = 2, icon = "rbxassetid://2856319694", effect = Effect_Lore, buy = 1000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 21 then
		return {name = "Name Tag", about = "Give a piece of equipment a special name.", rarity = 2, icon = "rbxassetid://2858147882", effect = Effect_Rename, buy = 2000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1}
	elseif self == 22 then
		return {name = "Leather Tunic", about = "A small tunic made of rough leather. Any protection is better than nothing.", icon = "rbxassetid://4054263398", slot = 2, gear = 8, min_level = 1, bonus = {[5] = 1}, buy = 50, sell = 40, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 23 then
		return {name = "Blue Potion", about = "A magical potion", icon = "rbxassetid://2528903811", effect = {"Heal", 0, 50}, stack = 32, buy = 70, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 24 then
		return {name = "Megaphone", about = "Send a message to all online Vesteria players.", rarity = 2, icon = "rbxassetid://3109212291", effect = Effect_Megaphone, stack = 99, buy = 2500, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 25 then
		return {name = "Elder Beard", about = "A beard stolen from an Elder Shroom", icon = "rbxassetid://2528901939", stack = 99, buy = 100, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 26 then
		return {name = "Mushroom Hat", about = "A unique mushroom-shaped hat found in the Mushroom Forest.", icon = "rbxassetid://2539157198", slot = 1, gear = 7, min_level = 5, bonus = {[9] = 10}, upgrade = {[9] = 1}, buy = 5000, sell = 1000, rarity = 0, damage = 0, attack_speed = nil, effect = nil, stack = 1}
	elseif self == 27 then
		return {name = "Red Mushroom", about = "A little red mushroom dropped by a felled Shroom", icon = "rbxassetid://2528902146", stack = 99, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, buy = 0}
	elseif self == 28 then
		return {name = "Mushroom Soup", about = "A hearty bowl of delicious mushroom soup. Fully recovers all HP and MP.", icon = "rbxassetid://3164341819", effect = Effect_FullHeal, stack = 8, buy = 50000, sell = 5000, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 29 then
		return {name = "Mushroom Spore", about = "A clump of spores dropped by a defeated Baby Shroom", icon = "rbxassetid://2538834712", stack = 99, buy = 100, sell = 10, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 30 then
		return {name = "Oak Axe", about = "A shoddy wooden axe that still gets the job done.", icon = "rbxassetid://5344158782", slot = 0, gear = 4, min_level = 1, damage = 2, bonus = {[11] = 3}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 31 then
		return {name = "Oak Pickaxe", about = "A shoddy wooden pickaxe that still gets the job done.", icon = "rbxassetid://5344159105", slot = 0, gear = 5, min_level = 1, damage = 2, bonus = {[12] = 3}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 32 then
		return {name = "Oak Polearm", about = "A sturdy polearm made from great oak. Great at felling large groups of monsters.", icon = "rbxassetid://2528901964", slot = 0, gear = 2, min_level = 6, damage = 11, attack_speed = 2, buy = 1500, sell = 450, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 33 then
		return {name = "Oak Wood", about = "The oak is well-known for its sturdy wood that is used in many recipes.", icon = "rbxassetid://5319820628", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 34 then
		return {name = "Pear", about = "A ripe pear bustling with flavor.", icon = "rbxassetid://2661683979", effect = {"Feast", 50, 10, 1, 60}, stack = 44, buy = 500, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 35 then
		return {name = "Mushtown Rune", about = "A magical gemstone that can be used to return to Mushtown.", icon = "rbxassetid://2747737875", effect = {"Rune", "Mushtown"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 36 then
		return {name = "Nilgarf Rune", about = "A magical gemstone that can be used to return to Nilgarf.", icon = "rbxassetid://3185379989", effect = {"Rune", "Nilgarf"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	elseif self == 37 then
		return {name = "Rusty Dagger", about = "Give your enemies little tetanus kisses.", icon = "rbxassetid://2528902431", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.08}, buy = 1500, sell = 600, rarity = 0, upgrade = {}, effect = nil, stack = 1}
	elseif self == 38 then
		return {name = "Oak Shoulder Pads", about = "Wooden protection that's quite effective against soft targets.", icon = "rbxassetid://2528902858", slot = 2, gear = 8, min_level = 3, bonus = {[5] = 2}, buy = 400, sell = 200, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 39 then
		return {name = "Pots and Pans", about = "It might not be metal plate, but you're getting there.", icon = "rbxassetid://4778835694", slot = 2, gear = 8, min_level = 5, bonus = {[5] = 3}, buy = 2000, sell = 400, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 40 then
		return {name = "Stick", about = "A particularly crisp stick.", icon = "rbxassetid://2528902878", slot = 0, gear = 0, min_level = 1, damage = 1, attack_speed = 3, buy = 100, sell = 20, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 41 then
		return {name = "Stone Axe", about = "A sharp stone axe built on a sturdier oak frame.", icon = "rbxassetid://5344159446", slot = 0, gear = 4, min_level = 3, damage = 4, bonus = {[11] = 5}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 42 then
		return {name = "Stone Pickaxe", about = "A sharp stone pickaxe built on a sturdier oak frame.", icon = "rbxassetid://5344159226", slot = 0, gear = 5, min_level = 3, damage = 4, bonus = {[12] = 5}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 43 then
		return {name = "Stone", about = "A chunk of rock that is used in many recipes.", icon = "rbxassetid://5431762747", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 44 then
		return {name = "Oak Bow", about = "For those who prefer to fight from afar.", icon = "rbxassetid://2744225022", slot = 0, gear = 3, min_level = 4, damage = 4, attack_speed = 2, buy = 900, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 45 then
		return {name = "Oak Club", about = "A heavy wooden club", icon = "rbxassetid://2528902806", slot = 0, gear = 0, min_level = 2, damage = 3, attack_speed = 3, buy = 200, sell = 150, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 46 then
		return {name = "Oak Dagger", about = "A small wooden blade that can be swung very quickly.", icon = "rbxassetid://2528902839", slot = 0, gear = 1, min_level = 4, damage = 3, attack_speed = 5, bonus = {[8] = 0.05}, buy = 700, sell = 160, rarity = 0, upgrade = {}, effect = nil, stack = 1}
	elseif self == 47 then
		return {name = "Old Fishing Rod", about = "An ancient rod once used to catch fish.", icon = "rbxassetid://2544830441", slot = 0, gear = 6, min_level = 3, damage = 26, buy = 400, sell = 150, rarity = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 48 then
		return {name = "Oak Sword", about = "A wooden apprentice sword.", icon = "rbxassetid://2528902907", slot = 0, gear = 0, min_level = 4, damage = 5, attack_speed = 3, buy = 800, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 49 then
		return {name = "Worn Boots", about = "A pair of hand-me-down leather boots to help you run longer.", icon = "rbxassetid://3377146671", slot = 3, gear = 8, min_level = 2, bonus = {[10] = 1}, buy = 8000, sell = 1500, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	else
		return {name = "Yellow Pufferfish", about = "You probably don't want to eat this fish.", icon = "rbxassetid://2539240983", effect = {"Poison", 500}, stack = 99, buy = 1000, sell = 500, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}}
	end
end

@native function rivet_top.stats_of(level: number, points: {any}, gear: {any}, food: {any})
	local base: {any} = {}

	for stat: number, by: number in points do
		base[stat] = (base[stat] or 0) + by
	end

	for stat: number, by: number in table.clone(food) do
		base[stat] = (base[stat] or 0) + by
	end

	local swing: number = 3
	local main_hand: number? = nil
	local off_hand: number? = nil

	for slot: number, item: number in gear do
		local info: {any} = rivet_top.Item_info(item)

		for stat: number, by: number in table.clone(info.bonus) do
			base[stat] = (base[stat] or 0) + by
		end

		if slot == 0 then
			main_hand = info.damage
			swing = info.attack_speed or swing
		elseif slot == 4 and info.gear == 0 then
			off_hand = info.damage
		elseif slot == 4 and (info.gear == 3 or info.gear == 1 or info.gear == 6) then
		else
			base[4] = (base[4] or 0) + info.damage
		end
	end

	local main: number? = main_hand

	if main ~= nil then
		local off: number? = off_hand

		if off ~= nil then
			base[4] = (base[4] or 0) + (main + off) / 2
		else
			base[4] = (base[4] or 0) + main
		end
	end

	local str: number = base[0] or 0
	local int: number = base[1] or 0
	local dex: number = base[2] or 0
	local vit: number = base[3] or 0
	local _25 = base[4] or 0
	local _26 = base[5] or 0
	local _27 = math.ceil(15 + 5 * level + 5 * vit + (base[6] or 0))
	if _27 * 0 ~= 0 then rivet_whole("math.ceil") end
	local _28 = _27
	local _29 = math.ceil(3 + 2 * level + int + (base[7] or 0))
	if _29 * 0 ~= 0 then rivet_whole("math.ceil") end
	return {level = level, str = str, int = int, dex = dex, vit = vit, damage = _25, defense = _26, max_health = _28, max_mana = _29, health_regen = 0.5 + 0.24 * level + 0.1 * vit, mana_regen = 1 + 0.035 * level + 0.05 * int, attack_speed = (swing - 3) / 3.5, critical_chance = 0.0016666666666666668 * dex + (base[8] or 0), block_chance = math.clamp(0.2 * (dex / (3 * level)), 0, 1), jump = 75 + (base[9] or 0), stamina = 3 + (base[10] or 0), luck = 1 + (base[13] or 0), woodcutting = math.max(base[11] or 1, 1), mining = math.max(base[12] or 1, 1), walk_speed = 18, greed = 1, wisdom = 1}
end

@native function rivet_top.blow(attack_: number, defense: number, str: number, critical_chance: number, block_chance: number, critical_roll: number, block_roll: number)
	local _30 = math.floor(attack_ - defense)
	if _30 * 0 ~= 0 then rivet_whole("math.floor") end
	local hit: {any} = {damage = math.max(0, _30), critical = false, blocked = false}

	if critical_chance > 0 and critical_chance >= critical_roll then
		hit.damage *= 2
		hit.critical = true
	end

	if block_chance > 0 and block_roll <= block_chance then
		hit.damage *= 0.25
		hit.blocked = true
	end

	hit.damage *= 1 + str / 160
	return hit
end

function rivet_top.exp_for_level(level: number)
	return 7 + 5 * (level - 2) + 4 * (level - 2) ^ 2
end

@native function rivet_top.exp_to_next_level(level: number)
	return rivet_top.exp_for_level(level + 1)
end

@native function rivet_top.quest_gold(level: number)
	local _31 = 100 + math.floor(level ^ 1.18 * 300)
	if _31 * 0 ~= 0 then rivet_whole("math.floor") end
	return _31
end

function rivet_top.quest_exp(level: number)
	return 10 + rivet_top.exp_to_next_level(level) * 0.6666666666666666 * level ^ (-0.16666666666666666)
end

function rivet_top.monster_exp(level: number)
	local kills_to_level: number = 7 * (1 + level ^ 1.21 - level ^ 1.1)
	return rivet_top.exp_to_next_level(level) / kills_to_level
end

@native function rivet_top.monster_gold(level: number)
	return 10 + 3 * (level - 1)
end

function rivet_top.stat_points(level: number)
	return 3 * (level - 1)
end

rivet_top.piles = {}
rivet_top.loot_folder = Instance.new("Folder")
rivet_top.loot_folder.Name = "Loot"
rivet_top.loot_folder.Parent = workspace

function rivet_top.rarity_color(rarity: number)
	if rarity == 0 then
		return Color3.fromRGB(230, 230, 230)
	elseif rarity == 1 then
		return Color3.fromRGB(80, 160, 255)
	else
		return Color3.fromRGB(255, 190, 40)
	end
end

@native function rivet_top.drop_loot(item: number, count_: number, at: vector, owners: {any}, fling: vector)
	local info: {any} = rivet_top.Item_info(item)
	local _32 = Instance.new("Part")
	_32.Name = info.name
	_32.Size = Vector3.new(1.2, 1.2, 1.2)
	_32.CFrame = CFrame.new(at)
	_32.Color = rivet_top.rarity_color(info.rarity)
	_32.Material = Enum.Material.Neon
	_32.AssemblyLinearVelocity = fling
	_32.Parent = rivet_top.loot_folder
	local loot = rivet_tag(_32, "Loot", "item", rivet_names_Item[item + 1], "count", count_)
	table.insert(rivet_top.piles, {loot = loot, owners = rivet_set_of(owners), open_at = workspace:GetServerTimeNow() + 60, took = {}})

	for _, owner in owners do
		remote_yours:FireClient(owner, loot)
	end

	task.delay(60, rivet_thread("`after` at loot.rivet:59", function()
		if loot.Parent ~= nil then
			remote_yours:FireAllClients(loot)
		end
	end, true))

	task.delay(240, rivet_thread("`after` at loot.rivet:65", @native function()
		do
			local _33 = 0

			for _34 = 1, #rivet_top.piles do
				local pile = rivet_top.piles[_34]

				if pile.loot ~= loot then
					_33 += 1
					rivet_top.piles[_33] = pile
				end
			end

			for _34 = #rivet_top.piles, _33 + 1, -1 do
				rivet_top.piles[_34] = nil
			end
		end

		loot:Destroy()
	end, true))
end

function rivet_top.drop_on_ground(item: number, count_: number, at: vector)
	rivet_top.drop_loot(item, count_, at, {}, Vector3.new(0, 10, 0))
	local _35 = #rivet_top.piles
	remote_yours:FireAllClients((rivet_top.piles[_35] or rivet_past_end(rivet_top.piles, _35)).loot)
end

local function pick_up(player, loot)
	local _37 = nil

	for _, pile: {any} in rivet_top.piles do
		if pile.loot == loot then
			_37 = pile
			break
		end
	end

	local _36 = _37

	if _36 == nil then
		return false
	end

	local pile: {any} = _36
	local root
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		root = rivet_child_sure(it, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return false
	end

	if not rivet_top.alive(player) or vector.magnitude(root.Position - loot.Position) > 11 then
		return false
	end

	return rivet_top.take(player, pile)
end

remote_pick_up.OnServerEvent:Connect(rivet_thread("remote `pick_up`", function(player, rivet_n, loot)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_pick_up_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	if not (typeof(loot) == "Instance" and loot:IsA("Part") and loot:HasTag("Loot")) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, loot
	rivet_answer(player, rivet_n, true, pick_up(player, loot))
end, true, rivet_unanswered, 1))

rivet_said[1] = {"pick_up", false, "i"}

@native function rivet_top.take(player, pile: {any})
	local loot = pile.loot
	local info: {any} = rivet_top.Item_info(rivet_Loot_item(loot))
	local open: boolean = workspace:GetServerTimeNow() >= pile.open_at or next(pile.owners) == nil

	if pile.took[player] ~= nil or not (open or pile.owners[player] ~= nil) then
		return false
	end

	local loot_item: number = rivet_Loot_item(loot)

	if loot_item == 8 then
		local hero: {any} = Hero.saves[player]

		if hero == nil then
			return false
		end

		local greed: number
		local it_: {any}? = Vitals.of[player]

		if it_ ~= nil then
			greed = it_.stats.greed
		else
			greed = nil
		end

		if greed == nil then
			greed = 1
		end

		local _38 = math.floor(rivet_Loot_count(loot) * greed)
		if _38 * 0 ~= 0 then rivet_whole("math.floor") end
		local gold: number = _38
		hero.gold += gold
		rivet_dirty(Hero, hero)
		remote_tell:FireClient(player, `+{gold} gold`)
	elseif rivet_top.give(player, loot_item, rivet_Loot_count(loot)) then
		remote_tell:FireClient(player, `+{rivet_Loot_count(loot)} {rivet_rich(info.name)}`)
	else
		remote_tell:FireClient(player, "Your bag is full")
		return false
	end

	local pile_owners: {any} = pile.owners
	pile_owners[player] = nil
	pile.took[player] = true

	if open or next(pile_owners) == nil then
		do
			local _39 = 0

			for _40 = 1, #rivet_top.piles do
				local other = rivet_top.piles[_40]

				if other.loot ~= loot then
					_39 += 1
					rivet_top.piles[_39] = other
				end
			end

			for _40 = #rivet_top.piles, _39 + 1, -1 do
				rivet_top.piles[_40] = nil
			end
		end

		loot:Destroy()
	end

	return true
end

function rivet_top.every(seconds: number, turn, life)
	if not (seconds > 0) then
		error(`\`every\` waits more than 0 seconds from one turn to the next, and this is {seconds}`)
	end

	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at rivet/prelude.rivet:12", @native function()
		local start: number = os.clock()
		local n: number = 1

		while true do
			task.wait(start + n * seconds - os.clock())
			rivet_run(turn)
			n = math.max(n + 1, (os.clock() - start) // seconds + 1)
		end
	end)), life))
end

rivet_top.TOWN_SPAWN = Vector3.new(0, 4, 0)

@native function rivet_top.Hero_points_left(self: {any})
	local spent: number = 0

	for _, by: number in self.points do
		spent += by
	end

	return rivet_top.stat_points(self.level) - spent
end

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:22", function(rivet_player, rivet_it: {any})
	local rivet_board = rivet_player:FindFirstChild("leaderstats")

	if rivet_board == nil then
		local _41 = Instance.new("Folder")
		_41.Name = "leaderstats"
		_41.Parent = rivet_player
		rivet_board = _41
	end

	do
		local _42 = Instance.new("IntValue")
		_42.Name = "Lvl"

		local function _43()
			_42.Value = rivet_it.level
		end

		rivet_follow(_42, _43, rivet_shows[10])
		_42.Parent = rivet_board
	end
end, true))

@native function rivet_top.refresh(player)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local food: {any} = {}

	for _, buff: {any} in vitals.food do
		local buff_stat: number = buff.stat
		food[buff_stat] = (food[buff_stat] or 0) + buff.by
	end

	local vitals_stats__: {any} = rivet_top.stats_of(hero.level, hero.points, hero.gear, food)
	vitals.stats = vitals_stats__
	rivet_dirty(Vitals, vitals)
	vitals.mana = math.min(vitals.mana, vitals_stats__.max_mana)
	rivet_dirty(Vitals, vitals)
	vitals.stamina = math.min(vitals.stamina, vitals_stats__.stamina)
	rivet_dirty(Vitals, vitals)
	local humanoid
	local it__ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it__ ~= nil then
		humanoid = rivet_child_sure(it__, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	local vitals_stats___: {any} = vitals.stats
	local walk: number = vitals_stats___.walk_speed
	humanoid.MaxHealth = vitals_stats___.max_health
	humanoid.UseJumpPower = true
	humanoid.WalkSpeed = if vitals.still then 0 else if vitals.running then walk * 2 + 1 else walk
	humanoid.JumpPower = if vitals.still or vitals.tired then 0 else vitals.stats.jump
end

@native function rivet_top.alive(player)
	local _45
	local it___ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it___ ~= nil then
		_45 = rivet_child_sure(it___, "Humanoid").Health
	else
		_45 = nil
	end

	local _44 = _45

	if _44 == nil then
		_44 = 0
	end

	return _44 > 0
end

function rivet_top.hurt(player, damage: number)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local humanoid
	local it____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it____ ~= nil then
		humanoid = rivet_child_sure(it____, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	vitals.fought = workspace:GetServerTimeNow()
	humanoid.Health -= damage
end

@native function rivet_top.gain_exp(player, amount: number)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	if hero.level >= 49 then
		return
	end

	hero.exp += amount
	rivet_dirty(Hero, hero)

	while hero.level < 49 and hero.exp >= rivet_top.exp_to_next_level(hero.level) do
		local hero_level: number = hero.level
		hero.exp -= rivet_top.exp_to_next_level(hero_level)
		rivet_dirty(Hero, hero)
		hero.level = hero_level + 1
		rivet_show(rivet_shows[10])
		rivet_dirty(Hero, hero)
		remote_leveled:FireAllClients(rivet_pack.leveled(player, hero.level))
		rivet_top.refresh(player)
		local humanoid
		local it_____ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it_____ ~= nil then
			humanoid = rivet_child_sure(it_____, "Humanoid")
		else
			humanoid = nil
		end

		if humanoid ~= nil then
			humanoid.Health = humanoid.MaxHealth
			rivet_sound_play(rivet_asset(asset_Cheers.level_up, humanoid.Parent or error("`humanoid.Parent` is nil")))
		end
	end
end

@native function rivet_top.give(player, item: number, count_: number)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return false
	end

	local most: number = rivet_top.Item_info(item).stack
	local hero_bag: {any} = hero.bag
	local room: number = (40 - #hero_bag) * most

	for _, stack: {any} in hero_bag do
		if stack.item == item then
			room = room + (most - stack.count)
		end
	end

	if room < count_ then
		return false
	end

	local left: number = count_

	for _, stack: {any} in hero_bag do
		if left > 0 and stack.item == item and stack.count < most then
			local stack_count: number = stack.count
			local put: number = math.min(left, most - stack_count)
			stack.count = stack_count + put
			rivet_dirty(Hero)
			left -= put
		end
	end

	while left > 0 do
		local put: number = math.min(left, most)
		table.insert(hero.bag, {item = item, count = put})
		rivet_dirty(Hero, hero)
		left -= put
	end

	return true
end

function rivet_top.take_one(hero: {any}, place: number)
	if place < 1 or place > #hero.bag then
		return nil
	end

	local stack: {any} = hero.bag[place] or rivet_past_end(hero.bag, place)
	stack.count -= 1
	rivet_dirty(Hero)

	if stack.count == 0 then
		rivet_list_remove(hero.bag, place)
		rivet_dirty(Hero, hero)
	end

	return stack.item
end

local function raise(player, rivet_b)
	if not remote_raise_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local stat = buffer.readu8(rivet_b, rivet_at)

	if stat > 13 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 2, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	if stat ~= 0 and stat ~= 1 and stat ~= 2 and stat ~= 3 then
		return
	end

	if rivet_top.Hero_points_left(hero) < 1 then
		return
	end

	local hero_points: {any} = hero.points
	hero_points[stat] = (hero_points[stat] or 0) + 1
	rivet_dirty(Hero, hero)
	rivet_top.refresh(player)
end

remote_raise.OnServerEvent:Connect(rivet_thread("remote `raise`", raise, true, nil, 2))
rivet_said[2] = {"raise", rivet_unpack.raise, {"Str", "Int", "Dex", "Vit", "Damage", "Defense", "MaxHealth", "MaxMana", "CriticalStrikeChance", "Jump", "Stamina", "Woodcutting", "Mining", "Luck"}}

local function equip(player, rivet_b)
	if not remote_equip_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local place
	place, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if place == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 3, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	if place < 1 or place > #hero.bag then
		return
	end

	local item: number = (hero.bag[place] or rivet_past_end(hero.bag, place)).item
	local info: {any} = rivet_top.Item_info(item)
	local slot: number = info.slot

	if slot == nil then
		return
	end

	local info_min_level: number = info.min_level

	if hero.level < info_min_level then
		remote_tell:FireClient(player, `{rivet_rich(info.name)} needs level {info_min_level}`)
		return
	end

	rivet_top.take_one(hero, place)
	local worn_: number? = hero.gear[slot]

	if worn_ ~= nil then
		rivet_top.give(player, worn_, 1)
	end

	hero.gear[slot] = item
	rivet_dirty(Hero, hero)
	rivet_top.refresh(player)
end

remote_equip.OnServerEvent:Connect(rivet_thread("remote `equip`", equip, true, nil, 3))
rivet_said[3] = {"equip", rivet_unpack.equip, "v"}

local function unequip(player, rivet_b)
	if not remote_unequip_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	if buffer.len(rivet_b) ~= 1 then
		return
	end

	local rivet_at = 0
	local slot = buffer.readu8(rivet_b, rivet_at)

	if slot > 5 then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 4, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local worn_: number = hero.gear[slot]

	if worn_ == nil then
		return
	end

	if not rivet_top.give(player, worn_, 1) then
		remote_tell:FireClient(player, "Your bag is full")
		return
	end

	hero.gear[slot] = nil
	rivet_dirty(Hero, hero)
	rivet_top.refresh(player)
end

remote_unequip.OnServerEvent:Connect(rivet_thread("remote `unequip`", unequip, true, nil, 4))
rivet_said[4] = {"unequip", rivet_unpack.unequip, {"Weapon", "Head", "Upper", "Lower", "Offhand", "Ammo"}}

local function use_item(player, rivet_b)
	if not remote_use_item_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local place
	place, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if place == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 5, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local humanoid
	local it______ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it______ ~= nil then
		humanoid = rivet_child_sure(it______, "Humanoid")
	else
		humanoid = nil
	end

	if humanoid == nil then
		return
	end

	if place < 1 or place > #hero.bag or humanoid.Health <= 0 then
		return
	end

	if workspace:GetServerTimeNow() - vitals.used < 1 then
		return
	end

	local item: number = (hero.bag[place] or rivet_past_end(hero.bag, place)).item
	local effect: {any} = rivet_top.Item_info(item).effect

	if effect == nil then
		return
	end

	local _46 = effect[1]

	if _46 == "Heal" then
		local health, mana = effect[2], effect[3]

		if health > 0 and humanoid.Health >= humanoid.MaxHealth then
			return
		end

		humanoid.Health += health
		vitals.mana = math.min(vitals.mana + mana, vitals.stats.max_mana)
		rivet_dirty(Vitals, vitals)
	elseif _46 == "FullHeal" then
		humanoid.Health = humanoid.MaxHealth
		vitals.mana = vitals.stats.max_mana
		rivet_dirty(Vitals, vitals)
	elseif _46 == "Feast" then
		local health, stat, by, seconds = effect[2], effect[3], effect[4], effect[5]
		humanoid.Health += health
		table.insert(vitals.food, {stat = stat, by = by, ends = workspace:GetServerTimeNow() + seconds})
		rivet_top.refresh(player)
	elseif _46 == "Poison" then
		local health = effect[2]
		humanoid.Health -= health

		if humanoid.Health <= 0 then
			remote_said:FireAllClients("☠ " .. player.Name .. " ate a Yellow Pufferfish ☠")
		end
	elseif _46 == "Rune" then
		local town = effect[2]

		if town ~= "Mushtown" then
			remote_tell:FireClient(player, `{rivet_rich(town)} is beyond these lands`)
			return
		end

		local it_______ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it_______ ~= nil then
			it_______:PivotTo(CFrame.new(rivet_top.TOWN_SPAWN))
		end
	else
		return
	end

	vitals.used = workspace:GetServerTimeNow()
	rivet_top.take_one(hero, place)
end

remote_use_item.OnServerEvent:Connect(rivet_thread("remote `use_item`", use_item, true, nil, 5))
rivet_said[5] = {"use_item", rivet_unpack.use_item, "v"}

local function drop_item(player, rivet_b)
	if not remote_drop_item_limit(player) then
		return
	end

	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local place
	place, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if place == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 6, rivet_b
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local root
	local it________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it________ ~= nil then
		root = rivet_child_sure(it________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if place < 1 or place > #hero.bag then
		return
	end

	local stack: {any} = rivet_list_remove(hero.bag, place)
	rivet_top.drop_on_ground(stack.item, stack.count, root.Position + root.CFrame.LookVector * 3)
end

remote_drop_item.OnServerEvent:Connect(rivet_thread("remote `drop_item`", drop_item, true, nil, 6))
rivet_said[6] = {"drop_item", rivet_unpack.drop_item, "v"}

local function go_home(player)
	rivet_top.send_home(player)
end

remote_go_home.OnServerEvent:Connect(rivet_thread("remote `go_home`", function(player)
	if not remote_go_home_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 7
	go_home(player)
end, nil, nil, 7))

rivet_said[7] = {"go_home", false}

function rivet_top.send_home(player)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	if not vitals.fallen then
		return
	end

	vitals.fallen = false
	rivet_dirty(Vitals, vitals)
	local hero_gold: number = hero.gold
	local _47 = hero_gold - math.floor(hero_gold * 0.1)
	if _47 * 0 ~= 0 then rivet_whole("math.floor") end
	hero.gold = _47
	rivet_dirty(Hero, hero)
	local next_: number = rivet_top.exp_to_next_level(hero.level)
	hero.exp = math.clamp(hero.exp - next_ * 0.2, 0, next_)
	rivet_dirty(Hero, hero)
	hero.last_spot = nil
	rivet_dirty(Hero, hero)
	player:LoadCharacterAsync()
end

Players.CharacterAutoLoads = false

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:377", function(player, _: {any})
	player:LoadCharacterAsync()
end))

function rivet_top.fell(player, at: CFrame)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.fallen = true
	rivet_dirty(Vitals, vitals)

	task.delay(3, rivet_thread("`after` at hero.rivet:385", function()
		local stone = Instance.new("Part")
		stone.Name = "Tombstone"
		stone.Size = Vector3.new(2, 3, 0.6)
		stone.CFrame = at
		stone.Color = Color3.fromRGB(120, 120, 125)
		stone.Material = Enum.Material.Slate
		stone.Anchored = true
		stone.CanCollide = false
		stone.Parent = workspace

		task.delay(300, rivet_thread("`after` at hero.rivet:397", function()
			stone:Destroy()
		end, true))
	end, true))

	task.delay(70, rivet_thread("`after` at hero.rivet:402", function()
		if vitals.fallen then
			rivet_top.send_home(player)
		end
	end))
end

rivet_live.spawned():Connect(rivet_thread("`on` at hero.rivet:409", function(player, character, life)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.running = false
	vitals.tired = false
	rivet_dirty(Vitals, vitals)
	vitals.still = false
	rivet_top.refresh(player)
	local character_Humanoid = rivet_child_sure(character, "Humanoid")
	character_Humanoid.Health = character_Humanoid.MaxHealth
	local vitals_stats: {any} = vitals.stats
	vitals.mana = vitals_stats.max_mana
	rivet_dirty(Vitals, vitals)
	vitals.stamina = vitals_stats.stamina
	rivet_dirty(Vitals, vitals)

	if not vitals.placed then
		vitals.placed = true
		local spot: vector? = hero.last_spot

		if spot ~= nil then
			character:PivotTo(CFrame.new(spot + Vector3.new(0, 3, 0)))
		end
	end

	local _48 = rivet_thread("`every` at hero.rivet:428", function()
		hero.last_spot = rivet_child_sure(character, "HumanoidRootPart").Position
		rivet_dirty(Hero, hero)
	end, true)

	rivet_top.every(5, _48, life)

	life:Connect(rivet_thread("`on` at hero.rivet:432", function()
		if rivet_child_sure(character, "Humanoid").Health > 0 then
			return
		end

		rivet_top.fell(player, rivet_child_sure(character, "HumanoidRootPart").CFrame)
	end, true))
end, true))

local _49 = rivet_thread("`every` at hero.rivet:443", @native function()
	for _, player in rivet_playing() do
		local vitals: {any} = Vitals.of[player]

		if vitals == nil then
			continue
		end

		local humanoid
		local it__________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it__________ ~= nil then
			humanoid = rivet_child_sure(it__________, "Humanoid")
		else
			humanoid = nil
		end

		if humanoid == nil then
			continue
		end

		if humanoid.Health <= 0 then
			continue
		end

		local now: number = workspace:GetServerTimeNow()
		local vitals_food: {any} = vitals.food
		local before: number = #vitals_food

		do
			local _50 = 0

			for _51 = 1, #vitals_food do
				local buff = vitals_food[_51]

				if buff.ends > now then
					_50 += 1
					vitals_food[_50] = buff
				end
			end

			for _51 = #vitals_food, _50 + 1, -1 do
				vitals_food[_51] = nil
			end
		end

		if #vitals_food ~= before then
			rivet_top.refresh(player)
		end

		local fighting: boolean = now - vitals.fought <= 4
		local health_times: number = if fighting then 0 else 1
		local mana_times: number = if fighting then 0.5 else 1
		local vitals_stats_: {any} = vitals.stats
		local vitals_health_pool: number = vitals.health_pool + vitals_stats_.health_regen * health_times * 0.5
		vitals.health_pool = vitals_health_pool
		local vitals_mana_pool: number = vitals.mana_pool + vitals_stats_.mana_regen * mana_times * 0.5
		vitals.mana_pool = vitals_mana_pool
		local _52 = math.floor(vitals_health_pool)
		if _52 * 0 ~= 0 then rivet_whole("math.floor") end
		local health: number = _52
		local _53 = math.floor(vitals_mana_pool)
		if _53 * 0 ~= 0 then rivet_whole("math.floor") end
		local mana: number = _53
		vitals.health_pool = vitals_health_pool - health
		vitals.mana_pool = vitals_mana_pool - mana

		if health > 0 then
			humanoid.Health = math.min(humanoid.Health + health, humanoid.MaxHealth)
		end

		if mana > 0 then
			vitals.mana = math.min(vitals.mana + mana, vitals.stats.max_mana)
			rivet_dirty(Vitals, vitals)
		end
	end
end, true)

rivet_top.every(1, _49, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.params = RaycastParams.new()

@native function rivet_top.ray(from: vector, to: vector, except: {any})
	rivet_top.params.ExcludeInstances = except
	local found: RaycastResult = workspace:Raycast(from, to - from, rivet_top.params)

	if found == nil then
		return nil
	end

	local found_Instance = found.Instance
	return {part = found_Instance, at = found.Position, normal = found.Normal, player = rivet_top.player_of(found_Instance)}
end

@native function rivet_top.player_of(part)
	local at = part.Parent

	while true do
		local here = at

		if here ~= nil then
			local body = here

			if not body:IsA("Model") then
				body = nil
			end

			if body ~= nil then
				local player = Players:GetPlayerFromCharacter(body)

				if player ~= nil then
					return player
				end
			end

			at = here.Parent
		else
			break
		end
	end

	return nil
end

@native function rivet_top.players_near(at: vector, reach: number, except: {any})
	local near: {any} = {}
	local away: {any} = {}

	for _, player in rivet_playing() do
		local body, _54, _55 = rivet_is_Character(player.Character, false)

		if body == nil then
			continue
		end

		local distance: number = vector.magnitude(_55.Position - at)

		if distance <= reach and _54.Health > 0 and not (table.find(except, player) ~= nil) then
			table.insert(near, player)
			away[player] = distance
		end
	end

	local function _56(a, b)
		return (away[a] or error("`away[a]` is nil")) < (away[b] or error("`away[b]` is nil"))
	end

	rivet_sort(near, _56)
	return near
end

rivet_top.VISION = math.rad(75)

function rivet_top.night()
	return Lighting.ClockTime < 5.9 or Lighting.ClockTime > 18.6
end

function rivet_top.Kind_info(self: number)
	if self == 0 then
		return {name = "Baby Shroom", level = 1, health = 6, damage = 2, exp = 3, gold = 5, speed = 12, attack_range = 2.5, attack_speed = 4, size = 3, drops = {{item = 8, chance = 0.75}, {item = 29, chance = 1}, {item = 29, chance = 0.14285714285714285}, {item = 15, chance = 0.08333333333333333}, {item = 45, chance = 0.025}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	elseif self == 1 then
		return {name = "Shroom", level = 3, health = 14, damage = 4, exp = 7, gold = 10, speed = 17, attack_range = 3.4, attack_speed = 1.5, size = 5, drops = {{item = 8, chance = 0.75}, {item = 27, chance = 1}, {item = 27, chance = 0.14285714285714285}, {item = 15, chance = 0.1}, {item = 23, chance = 0.06666666666666667}, {item = 48, chance = 0.0125}, {item = 22, chance = 0.01}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	elseif self == 2 then
		return {name = "Elder Shroom", level = 5, health = 30, damage = 8, defense = 1, exp = 20, gold = 25, speed = 10, attack_range = 6, attack_speed = 3.2, size = 7, drops = {{item = 8, chance = 0.75}, {item = 25, chance = 1}, {item = 27, chance = 0.14285714285714285}, {item = 29, chance = 0.14285714285714285}, {item = 15, chance = 0.125}, {item = 23, chance = 0.08333333333333333}, {item = 2, chance = 0.025}, {item = 35, chance = 0.008333333333333333}, {item = 38, chance = 0.006666666666666667}, {item = 49, chance = 0.005}}, aggression_range = 35, resilient = false, scales = true}
	elseif self == 3 then
		return {name = "Chicken", level = 2, health = 10, damage = 10, exp = 10, gold = 10, speed = 6, attack_range = 2, attack_speed = 2, size = 2.5, drops = {{item = 5, chance = 0.5}, {item = 6, chance = 1}, {item = 7, chance = 0.7}}, defense = 0, aggression_range = 35, resilient = false, scales = true}
	else
		return {name = "Dummy", level = 1, health = 1000000000, damage = 0, exp = 1, gold = 0, speed = 0, attack_range = 0, attack_speed = 0, size = 5, drops = {}, resilient = true, scales = false, defense = 0, aggression_range = 35}
	end
end

rivet_top.brains = {}
rivet_top.foe_folder = Instance.new("Folder")
rivet_top.foe_folder.Name = "Foes"
rivet_top.foe_folder.Parent = workspace
rivet_top.dice = Random.new()

function rivet_top.flat(v: vector)
	return Vector3.new(v.X, 0, v.Z)
end

function rivet_top.health_of(part)
	local foe = rivet_as_tag(part, "Foe", "Part")

	if foe ~= nil then
		return rivet_Foe_health(foe)
	end

	local _58
	local it____________
	local it___________ = rivet_top.player_of(part)

	if it___________ ~= nil then
		it____________ = rivet_as_kids(it___________.Character, rivet_kids_Character, false)
	else
		it____________ = nil
	end

	if it____________ ~= nil then
		_58 = rivet_child_sure(it____________, "Humanoid").Health
	else
		_58 = nil
	end

	local _57 = _58

	if _57 == nil then
		_57 = 0
	end

	return _57
end

@native function rivet_top.see_through()
	local past: {any} = {rivet_top.foe_folder, rivet_top.loot_folder}

	for _, player in rivet_playing() do
		local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if body ~= nil then
			table.insert(past, body)
		end
	end

	return past
end

@native function rivet_top.sees(brain: {any}, target, range: number, cone: boolean)
	local brain_body__ = brain.body
	local from: vector = brain_body__.Position
	local way: vector = target.Position - from

	if cone and vector.magnitude(way) > brain.detection then
		local look: vector = brain_body__.CFrame.LookVector

		if math.acos(math.clamp(vector.dot(look, vector.normalize(way)), -1, 1)) > brain.vision then
			return false
		end
	end

	return rivet_top.ray(from, from + vector.normalize(way) * math.min(vector.magnitude(way), range), rivet_top.see_through()) == nil
end

@native function rivet_top.sight(brain: {any}, range: number?, cone: boolean, attacker)
	local first = attacker or (brain.target or brain.nearest)
	local one = first

	if one ~= nil then
		if rivet_top.sees(brain, one, range or 200, cone) then
			brain.nearest = one
			brain.target = one
			return true
		end
	end

	for _, other in brain.nearby do
		if vector.magnitude(other.Position - brain.body.Position) <= brain.aggression and rivet_top.sees(brain, other, range or 200, cone) then
			brain.nearest = other
			brain.target = other
			return true
		end
	end

	return false
end

function rivet_top.gap(brain: {any}, target)
	local size: number = vector.magnitude(target.Size) / 2
	local brain_body___ = brain.body
	return math.max(0, vector.magnitude(target.Position - brain_body___.Position) - brain_body___.Size.X / 2 - size / 2)
end

function rivet_top.stop(brain: {any})
	brain.push.VectorVelocity = Vector3.new(0, 0, 0)
end

function rivet_top.move(brain: {any}, toward: vector, speed: number)
	local from: vector = brain.body.Position
	local way: vector = rivet_top.flat(toward - from)

	if vector.magnitude(way) < 0.01 then
		rivet_top.stop(brain)
		return
	end

	brain.push.VectorVelocity = vector.normalize(way) * speed
	brain.turn.CFrame = CFrame.lookAt(from, from + way)
end

function rivet_top.become(brain: {any}, mood: number)
	local brain_body____ = brain.body

	if rivet_Foe_mood(brain_body____) ~= mood then
		brain_body____:SetAttribute("mood", rivet_names_Mood[mood + 1])
		brain.since = os.clock()
	end
end

function rivet_top.roam(brain: {any})
	if os.clock() - brain.last_roam < 5 and brain.next_turn == nil then
		return false
	end

	local turn: number = brain.next_turn or rivet_top.dice:NextInteger(1, 360)
	brain.next_turn = nil
	local rad: number = math.rad(turn)
	local brain_body_____ = brain.body
	local from: vector = rivet_top.flat(brain_body_____.Position)
	local goal: vector = from + Vector3.new(math.cos(rad), 0, math.sin(rad)) * rivet_top.dice:NextInteger(10, 50)
	local up: vector = Vector3.new(0, brain_body_____.Size.Y / 2, 0)
	local way: vector = goal - from - up
	local hit: {any}? = rivet_top.ray(brain_body_____.Position + up, brain_body_____.Position + up + way, rivet_top.see_through())
	local end_: vector = (if hit ~= nil then hit.at else nil) or brain.body.Position + up + way
	local brain_body______ = brain.body
	local size: number = brain_body______.Size.X

	if vector.magnitude(end_ - brain_body______.Position) < size then
		brain.last_roam = os.clock() - 4.5
		return false
	end

	brain.roam_from = from
	brain.roam_to = rivet_top.flat(end_ - vector.normalize(way) * size / 2)
	brain.roam_turn = turn
	brain.last_roam = os.clock()
	return true
end

function rivet_top.follow(brain: {any}, target)
	if rivet_top.health_of(target) <= 0 then
		brain.target = nil
		rivet_top.become(brain, 1)
		return
	end

	if not rivet_top.sight(brain, nil, false, nil) then
		brain.target = nil
		rivet_top.stop(brain)
		rivet_top.become(brain, 1)
		return
	end

	rivet_top.move(brain, target.Position + target.AssemblyLinearVelocity * 0.1, brain.speed)

	if rivet_top.gap(brain, target) <= brain.range then
		rivet_top.become(brain, 4)
	end
end

function rivet_top.ready(brain: {any}, target)
	if rivet_top.health_of(target) <= 0 then
		brain.target = nil
		rivet_top.become(brain, 1)
		return
	end

	if rivet_top.gap(brain, target) > brain.range then
		rivet_top.become(brain, 3)
	elseif os.clock() - brain.last_attack >= brain.attack_speed then
		brain.last_attack = os.clock()
		rivet_top.become(brain, 5)
	else
		rivet_top.stop(brain)
	end
end

function rivet_top.attack(brain: {any}, target)
	local from: vector = brain.body.Position
	brain.turn.CFrame = CFrame.lookAt(from, Vector3.new(target.Position.X, from.Y, target.Position.Z))

	if vector.magnitude(target.AssemblyLinearVelocity) > 3 then
		rivet_top.move(brain, target.Position, brain.speed * 0.7)
	else
		rivet_top.stop(brain)
	end

	rivet_top.strike(brain, target)
	rivet_top.become(brain, 6)
end

function rivet_top.think(brain: {any})
	local body = brain.body
	local _59 = rivet_Foe_mood(body)

	if _59 == 0 then
		if brain.nearest ~= nil then
			rivet_top.become(brain, 1)
		end
	elseif _59 == 1 then
		rivet_top.stop(brain)

		if brain.target ~= nil then
			rivet_top.become(brain, 3)
			return
		end

		local nearest = brain.nearest

		if nearest ~= nil then
			local brain_aggression: number = brain.aggression

			if vector.magnitude(nearest.Position - body.Position) <= brain_aggression and rivet_top.sight(brain, brain_aggression, true, nil) then
				brain.next_turn = nil
				brain.target = brain.nearest
				rivet_top.become(brain, 3)
			elseif rivet_top.roam(brain) then
				rivet_top.become(brain, 2)
			end
		elseif os.clock() - brain.since >= 3 then
			rivet_top.become(brain, 0)
		end
	elseif _59 == 2 then
		if brain.target ~= nil then
			rivet_top.become(brain, 3)
			return
		end

		local nearest = brain.nearest

		if nearest ~= nil then
			local brain_aggression_: number = brain.aggression

			if vector.magnitude(nearest.Position - body.Position) <= brain_aggression_ and rivet_top.sight(brain, brain_aggression_, true, nil) then
				brain.target = brain.nearest
				rivet_top.become(brain, 3)
				return
			end
		end

		local brain_roam_from: vector = brain.roam_from
		local gone: number = vector.magnitude(rivet_top.flat(body.Position) - brain_roam_from)
		local brain_roam_to: vector = brain.roam_to
		local whole: number = vector.magnitude(brain_roam_to - brain_roam_from)
		rivet_top.move(brain, brain_roam_to, brain.speed)

		if gone >= whole then
			local turn: number? = brain.roam_turn

			if turn ~= nil then
				if rivet_top.dice:NextNumber() > 0.5 then
					brain.next_turn = turn + rivet_top.dice:NextInteger(-35, 35)
				end
			end

			rivet_top.stop(brain)
			rivet_top.become(brain, 1)
			return
		end

		local ahead: vector = body.Position + brain.push.VectorVelocity / 4
		local ground_here: {any}? = rivet_top.ray(body.Position, body.Position - Vector3.new(0, 50, 0), rivet_top.see_through())
		local ground_ahead: {any}? = rivet_top.ray(ahead, ahead - Vector3.new(0, 50, 0), rivet_top.see_through())
		local drop: number = ((if ground_here ~= nil then ground_here.at.Y else nil) or 0) - ((if ground_ahead ~= nil then ground_ahead.at.Y else nil) or -50)
		local stuck: boolean = os.clock() - brain.last_roam >= 1 and vector.magnitude(body.AssemblyLinearVelocity) <= brain.speed / 10

		if drop >= math.max(body.Size.Y, 6) or stuck then
			rivet_top.stop(brain)
			rivet_top.become(brain, 1)
		end
	elseif _59 == 3 then
		local target = brain.target

		if target ~= nil then
			rivet_top.follow(brain, target)
		else
			rivet_top.become(brain, 1)
		end
	elseif _59 == 4 then
		local target = brain.target

		if target ~= nil then
			rivet_top.ready(brain, target)
		else
			rivet_top.become(brain, 1)
		end
	elseif _59 == 5 then
		local target = brain.target

		if target ~= nil then
			rivet_top.attack(brain, target)
		else
			rivet_top.become(brain, 1)
		end
	elseif _59 == 6 then
		if os.clock() - brain.since >= 0.2 then
			rivet_top.become(brain, 4)
		end
	else
	end
end

function rivet_top.strike(brain: {any}, target)
	if brain.damage <= 0 then
		return
	end

	task.delay(0.3, rivet_thread("`after` at foes.rivet:499", function()
		if rivet_Foe_mood(brain.body) == 7 or rivet_top.gap(brain, target) > brain.range + 1 then
			return
		end

		local player = rivet_top.player_of(target)

		if player ~= nil then
			local stats: {any}
			local it________________: {any}? = Vitals.of[player]

			if it________________ ~= nil then
				stats = it________________.stats
			else
				stats = nil
			end

			if stats == nil then
				return
			end

			local hit: {any} = rivet_top.blow(brain.damage, stats.defense, 0, 0, stats.block_chance, 1, rivet_top.dice:NextNumber())
			rivet_top.hurt(player, hit.damage)
			remote_struck:FireAllClients(target.Position, hit.damage, false, hit.blocked)
		else
			local _60 = nil

			for _, other: {any} in rivet_top.brains do
				if other.body == target then
					_60 = other
					break
				end
			end

			local other: {any}? = _60

			if other ~= nil then
				rivet_top.hurt_foe(other, brain.damage, nil, false)
			end
		end
	end, true))
end

@native function rivet_top.hurt_foe(brain: {any}, damage: number, by, critical: boolean)
	local body = brain.body
	local body_health: number = rivet_Foe_health(body)

	if body_health <= 0 then
		return
	end

	local body_max_health: number = rivet_Foe_max_health(body)
	local left: number = math.clamp(body_health - damage, -99999999, body_max_health)
	local counted: number = body_health - math.clamp(left, 0, body_max_health)
	body:SetAttribute("health", left)
	remote_struck:FireAllClients(body.Position, damage, critical, false)
	local player = by

	if player ~= nil then
		if damage > 0 then
			local root
			local it_________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

			if it_________________ ~= nil then
				root = rivet_child_sure(it_________________, "HumanoidRootPart")
			else
				root = nil
			end

			if root ~= nil then
				local target = brain.target

				if target ~= nil then
					local mine: number = vector.magnitude(root.Position - body.Position)
					local theirs: number = vector.magnitude(target.Position - body.Position)

					if target ~= root and (mine < theirs or rivet_top.dice:NextNumber() <= 0.3) then
						brain.target = root
					end
				elseif rivet_Foe_mood(body) ~= 7 then
					if rivet_top.sight(brain, nil, false, root) then
						rivet_top.become(brain, 3)
					elseif rivet_Foe_mood(body) == 0 then
						rivet_top.become(brain, 1)
					end
				end
			end

			local brain_dealt: {any} = brain.dealt
			brain_dealt[player] = (brain_dealt[player] or 0) + counted
		end
	end

	if rivet_Foe_health(body) <= 0 then
		rivet_top.reward(brain)
		rivet_top.stop(brain)
		rivet_top.become(brain, 7)
		body.Anchored = true
		body.CanCollide = false

		task.delay(5, rivet_thread("`after` at foes.rivet:559", function()
			body:Destroy()
		end, true))
	end
end

@native function rivet_top.brain_of(foe)
	local _61 = nil

	for _, brain: {any} in rivet_top.brains do
		if brain.body == foe then
			_61 = brain
			break
		end
	end

	return _61
end

@native function rivet_top.reward(brain: {any})
	if brain.rewarded then
		return
	end

	brain.rewarded = true
	local info: {any} = rivet_top.Kind_info(rivet_Foe_kind(brain.body))
	local owners: {any} = {}
	local dealers: number = 0

	for player, dealt: number in brain.dealt do
		if player.Parent ~= nil and dealt > 0 then
			table.insert(owners, player)
		end

		if dealt > 1 and rivet_top.alive(player) then
			dealers += 1
		end
	end

	if #owners == 0 then
		return
	end

	local together: number = math.max(dealers, 1) ^ 0.3333333333333333
	local exp: number = info.exp * together * brain.exp_times
	local lots: number = together * brain.loot_times

	for _, player in owners do
		local wisdom: number
		local it__________________: {any}? = Vitals.of[player]

		if it__________________ ~= nil then
			wisdom = it__________________.stats.wisdom
		else
			wisdom = nil
		end

		if wisdom == nil then
			wisdom = 1
		end

		local _62 = math.ceil(exp / math.max(dealers, 1) * wisdom)
		if _62 * 0 ~= 0 then rivet_whole("math.ceil") end
		rivet_top.gain_exp(player, _62)
	end

	local at: vector = brain.body.Position
	local _63 = math.ceil(lots)
	if _63 * 0 ~= 0 then rivet_whole("math.ceil") end

	for n = 1, _63 do
		for _, drop: {any} in info.drops do
			local _65 = math.floor(lots)
			if _65 * 0 ~= 0 then rivet_whole("math.floor") end
			local _64 = n > _65

			if _64 then
				local _66 = rivet_top.dice:NextNumber()
				local _67 = math.floor(lots)
				if _67 * 0 ~= 0 then rivet_whole("math.floor") end
				_64 = _66 >= lots - _67
			end

			if _64 then
				continue
			end

			local chance: number = drop.chance

			while chance > rivet_top.dice:NextNumber() do
				chance -= 1
				local drop_item_: number = drop.item
				local drop_info: {any} = rivet_top.Item_info(drop_item_)
				local unique: boolean = drop_info.rarity ~= 0 or drop_info.slot ~= nil
				local given: {any}

				if unique then
					local _68 = rivet_top.dice:NextInteger(1, #owners)
					given = {owners[_68] or rivet_past_end(owners, _68)}
				else
					given = table.clone(owners)
				end

				local count_: number

				if drop_item_ == 8 then
					local _69 = math.ceil(together * brain.gold_times * info.gold)
					if _69 * 0 ~= 0 then rivet_whole("math.ceil") end
					count_ = _69
				else
					count_ = 1
				end

				local fling: vector = Vector3.new((rivet_top.dice:NextNumber() - 0.5) * 24, (2 + rivet_top.dice:NextNumber()) * 30, (rivet_top.dice:NextNumber() - 0.5) * 24) * (1 + (lots - 1) / 27)
				rivet_top.drop_loot(drop_item_, count_, at, given, fling)
			end
		end
	end
end

@native function rivet_top.spawn_spot(region_)
	local past: {any} = rivet_top.see_through()
	table.insert(past, region_)

	for _ = 1, 5 do
		local x: number = 0.9 * rivet_top.dice:NextInteger(-region_.Size.X // 2, region_.Size.X // 2)
		local z: number = 0.9 * rivet_top.dice:NextInteger(-region_.Size.Z // 2, region_.Size.Z // 2)
		local top: vector = (region_.CFrame * CFrame.new(x, region_.Size.Y / 2, z)).Position
		local hit: {any}? = rivet_top.ray(top, top - Vector3.new(0, region_.Size.Y, 0), past)

		if hit ~= nil then
			return hit.at
		end
	end

	return nil
end

function rivet_top.spawn_foe(region_)
	local info: {any} = rivet_top.Kind_info(rivet_Spawns_kind(region_))
	local at: vector = rivet_top.spawn_spot(region_)

	if at == nil then
		return nil
	end

	local level: number = info.level
	local scale: number = 1
	local health_times: number = 1
	local damage_times: number = 1
	local info_attack_range: number = info.attack_range
	local range: number = info_attack_range
	local aggression: number = info.aggression_range
	local attack_speed: number = info.attack_speed
	local speed: number = info.speed
	local detection: number = info_attack_range * 1.5
	local vision: number = rivet_top.VISION
	local exp_times: number = 1
	local gold_times: number = 1
	local loot_times: number = 1
	local giant: boolean = false
	local boosted: boolean = rivet_top.night()

	if boosted then
		level += 1
		health_times *= 1.25
		damage_times *= 1.25
		exp_times *= 1.25
		loot_times *= 1.25
		gold_times *= 1.25
		aggression *= 2
		attack_speed *= 0.8
		speed *= 1.1
		range *= 1.1
		detection *= 2
		vision *= 1.25
	end

	local info_scales: boolean = info.scales

	if info_scales and rivet_top.night() and rivet_top.dice:NextInteger(1, 750) == 13 then
		giant = true
		level += 1
		scale = 2
		health_times *= 70
		loot_times = 10
		exp_times *= 35
		gold_times *= 2.5
		damage_times *= 1.75
		range *= 2
	elseif info_scales then
		scale = 1 + rivet_top.dice:NextInteger(-5, 5) / 100
		range *= scale
	end

	local size: number = info.size * scale
	local health: number = info.health * health_times
	local place: CFrame = CFrame.new(at + Vector3.new(0, size, 0)) * CFrame.Angles(0, math.rad(math.random(1, 360)), 0)
	local part = Instance.new("Part")
	part.Name = info.name
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = place
	part.Transparency = 1
	part.CustomPhysicalProperties = PhysicalProperties.new(5, 0.4, 0.2)
	local center = Instance.new("Attachment")
	center.Parent = part
	local push = Instance.new("LinearVelocity")
	push.Attachment0 = center
	push.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	push.MaxAxesForce = Vector3.new(1, 0, 1) * 10000 * size ^ 3
	push.VectorVelocity = Vector3.new(0, 0, 0)
	push.Parent = part
	local turn = Instance.new("AlignOrientation")
	turn.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turn.Attachment0 = center
	turn.RigidityEnabled = true
	turn.Parent = part
	part.Parent = rivet_top.foe_folder
	turn.CFrame = place
	part:SetNetworkOwner()
	local body = rivet_tag(part, "Foe", "kind", rivet_names_Kind[rivet_Spawns_kind(region_) + 1], "level", level, "health", health, "max_health", health, "giant", giant)
	local brain: {any} = {body = body, region = region_, push = push, turn = turn, speed = speed, damage = info.damage * damage_times, defense = info.defense, range = range, aggression = aggression, attack_speed = attack_speed, detection = detection, vision = vision, exp_times = exp_times, gold_times = gold_times, loot_times = loot_times, boosted = boosted, since = os.clock(), target = nil, nearest = nil, nearby = {}, attacker = nil, last_attack = -math.huge, last_roam = -math.huge, roam_from = Vector3.new(0, 0, 0), roam_to = Vector3.new(0, 0, 0), roam_turn = nil, next_turn = nil, dealt = {}, rewarded = false}
	table.insert(rivet_top.brains, brain)
	return brain
end

@native function rivet_top.look_around(brain: {any})
	local body = brain.body
	local near: {any} = {}
	local nearest = nil
	local nearest_far: number = 999

	for _, player in rivet_playing() do
		local root
		local it___________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it___________________ ~= nil then
			root = rivet_child_sure(it___________________, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		if not rivet_top.alive(player) then
			continue
		end

		local far: number = vector.magnitude(root.Position - body.Position)

		if far < 200 then
			table.insert(near, root)

			if far <= nearest_far then
				nearest = root
				nearest_far = far
			end
		end
	end

	local body_kind: number = rivet_Foe_kind(body)

	for _, other: {any} in rivet_top.brains do
		local other_body = other.body

		if rivet_Foe_kind(other_body) == body_kind or rivet_Foe_health(other_body) <= 0 then
			continue
		end

		local far: number = vector.magnitude(other_body.Position - body.Position)

		if far < 200 then
			table.insert(near, other_body)

			if far <= nearest_far then
				nearest = other_body
				nearest_far = far
			end
		end
	end

	local target = brain.target

	if target ~= nil then
		if target.Parent == nil or rivet_top.health_of(target) <= 0 then
			brain.target = nil
		end
	end

	local brain_nearest = brain.nearest

	if brain_nearest ~= brain.target or brain_nearest == nil then
		brain.nearest = nearest
	end

	brain.nearby = near

	if nearest_far >= 100 and brain.boosted and not rivet_top.night() then
		body:SetAttribute("health", 0)
		body:Destroy()
		return
	end

	rivet_top.think(brain)
end

local _70 = rivet_thread("`every` at foes.rivet:828", @native function()
	for _, brain: {any} in rivet_top.brains do
		local brain_body = brain.body

		if rivet_Foe_mood(brain_body) ~= 7 and brain_body.Parent ~= nil then
			rivet_top.look_around(brain)
		end
	end

	do
		local function _71(brain: {any})
			local brain_body_ = brain.body
			return brain_body_.Parent ~= nil and rivet_Foe_mood(brain_body_) ~= 7
		end

		local _72 = _71
		local _73 = 0

		for _74 = 1, #rivet_top.brains do
			local _75 = rivet_top.brains[_74]

			if _72(_75) then
				_73 += 1
				rivet_top.brains[_73] = _75
			end
		end

		for _74 = #rivet_top.brains, _73 + 1, -1 do
			rivet_top.brains[_74] = nil
		end
	end
end, true)

rivet_top.every(0.2, _70, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.spawn_turns = 0

local _76 = rivet_thread("`every` at foes.rivet:842", @native function()
	rivet_top.spawn_turns += 1

	if not rivet_top.night() and rivet_top.spawn_turns % 2 == 1 then
		return
	end

	for _, region_ in rivet_tagged("Spawns", "Part") do
		local crowd: number = 1

		if RunService:IsStudio() then
			crowd = 0.75
		end

		if rivet_top.night() then
			crowd *= 1.5
		end

		local _77 = {}
		local _78 = 0

		for _, brain: {any} in rivet_top.brains do
			if brain.region == region_ then
				_78 += 1
				_77[_78] = brain
			end
		end

		local living: number = #_77
		local _79 = math.ceil(rivet_Spawns_count(region_) * crowd)
		if _79 * 0 ~= 0 then rivet_whole("math.ceil") end

		if living < _79 then
			rivet_top.spawn_foe(region_)
		end
	end
end, true)

rivet_top.every(5, _76, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.dice_ = Random.new()

function rivet_top.reach_of(gear: number?)
	local held: number = gear

	if held == nil then
		return 4
	end

	if held == 2 then
		return 9
	elseif held == 0 then
		return 7
	else
		return 6
	end
end

input_Fight.attack.Pressed:Connect(rivet_thread("`on` at fight.rivet:36", @native function(player, aim: {any})
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local root
	local it____________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it____________________ ~= nil then
		root = rivet_child_sure(it____________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	if not rivet_top.alive(player) then
		return
	end

	local now: number = workspace:GetServerTimeNow()

	if now - vitals.swung < 0.6 / (1 + vitals.stats.attack_speed) then
		return
	end

	vitals.swung = now
	local weapon: number? = hero.gear[0]
	local gear: number? = if weapon ~= nil then rivet_top.Item_info(weapon).gear else nil
	local hit: {any} = {}

	if gear == 3 then
		local _80 = hero.bag
		local _81 = nil

		for _, stack: {any} in _80 do
			if stack.item == 4 then
				_81 = stack
				break
			end
		end

		local arrow: {any} = _81

		if arrow == nil then
			return
		end

		arrow.count -= 1
		rivet_dirty(Hero)

		do
			local _82 = hero.bag
			local _83 = 0

			for _84 = 1, #_82 do
				local stack = _82[_84]

				if stack.count > 0 then
					_83 += 1
					_82[_83] = stack
				end
			end

			for _84 = #_82, _83 + 1, -1 do
				_82[_84] = nil
			end
		end

		rivet_dirty(Hero, hero)
		local way: vector = vector.normalize(aim.at - root.Position)
		local shot: {any} = rivet_top.ray(root.Position, root.Position + way * 120, {rivet_as_kids(player.Character, rivet_kids_Character, false) or error("`player.Character` is nil")})

		if shot == nil then
			return
		end

		local foe = rivet_as_tag(shot.part, "Foe", "Part")

		if foe == nil then
			return
		end

		table.insert(hit, foe)
	else
		local reach: number = rivet_top.reach_of(gear)
		local aim_at: vector = aim.at
		local ahead: vector = Vector3.new(aim_at.X - root.Position.X, 0, aim_at.Z - root.Position.Z)
		local facing: vector = if vector.magnitude(ahead) > 0.1 then vector.normalize(ahead) else root.CFrame.LookVector
		rivet_sound_play(rivet_asset(asset_Swings.slash, root))

		for _, foe in rivet_tagged("Foe", "Part") do
			local way: vector = foe.Position - root.Position
			local gap_: number = vector.magnitude(way) - foe.Size.X / 2

			if rivet_Foe_health(foe) > 0 and gap_ <= reach and vector.dot(vector.normalize(Vector3.new(way.X, 0, way.Z)), facing) >= 0.3 then
				table.insert(hit, foe)
			end
		end
	end

	vitals.fought = now
	local stats: {any} = vitals.stats

	for _, foe in hit do
		local brain: {any} = rivet_top.brain_of(foe)

		if brain == nil then
			continue
		end

		local blow_hit: {any} = rivet_top.blow(stats.damage, brain.defense, stats.str, stats.critical_chance, 0, rivet_top.dice_:NextNumber(), 1)
		rivet_top.hurt_foe(brain, blow_hit.damage, player, blow_hit.critical)
	end
end, true, nil, 11))

rivet_top.WHITE = Color3.fromRGB(245, 240, 230)
rivet_top.INK = Color3.fromRGB(30, 24, 20)
rivet_top.BAR_BACK = Color3.fromRGB(40, 20, 20)
rivet_top.BAR = Color3.fromRGB(220, 60, 50)

input_Move.run.StateChanged:Connect(rivet_thread("`on` at moves.rivet:15", function(player, held: boolean)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.running = held and not vitals.tired and rivet_top.alive(player)
	rivet_top.refresh(player)
end, true, nil, 14))

function rivet_top.tire(player)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.tired = true
	rivet_dirty(Vitals, vitals)
	vitals.running = false
	rivet_top.refresh(player)

	task.delay(2, rivet_thread("`after` at moves.rivet:27", function()
		vitals.tired = false
		rivet_dirty(Vitals, vitals)
		vitals.stamina = 0
		rivet_dirty(Vitals, vitals)
		rivet_top.refresh(player)
	end, true))
end

@native function rivet_top.breathe(player, seconds: number, moving: boolean)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local most: number = vitals.stats.stamina

	if vitals.running and moving then
		vitals.stamina = math.max(vitals.stamina - seconds, 0)
		rivet_dirty(Vitals, vitals)
	elseif not vitals.tired and workspace:GetServerTimeNow() - vitals.jumped > 1 then
		vitals.stamina = math.min(vitals.stamina + most * seconds / 3, most)
		rivet_dirty(Vitals, vitals)
	end

	if vitals.stamina <= 0 and not vitals.tired and rivet_top.alive(player) then
		rivet_top.tire(player)
	end
end

local function jumped(player)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.jumped = workspace:GetServerTimeNow()
	vitals.stamina = math.max(vitals.stamina - 0.5, 0)
	rivet_dirty(Vitals, vitals)
end

remote_jumped.OnServerEvent:Connect(rivet_thread("remote `jumped`", function(player)
	if not remote_jumped_limit(player) then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 8
	jumped(player)
end, true, nil, 8))

rivet_said[8] = {"jumped", false}

local _85 = rivet_thread("`every` at moves.rivet:75", @native function()
	for _, player in rivet_playing() do
		local root
		local it______________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it______________________ ~= nil then
			root = rivet_child_sure(it______________________, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		rivet_top.breathe(player, 0.1, vector.magnitude(root.AssemblyLinearVelocity) > 0.2)
	end
end, true)

rivet_top.every(0.1, _85, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))

function rivet_top.shelf()
	return {15, 23, 3, 4, 22, 38, 48, 46, 45, 44, 30, 31, 47, 35}
end

function rivet_top.price(item: number)
	return math.max(rivet_top.Item_info(item).buy, 1)
end

@native function rivet_top.near_keeper(player)
	local root
	local it_______________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_______________________ ~= nil then
		root = rivet_child_sure(it_______________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return false
	end

	for _, keeper in rivet_tagged("Keeper", "Part") do
		if vector.magnitude(keeper.Position - root.Position) <= 16 then
			return true
		end
	end

	return false
end

local function buy(player, item: number, count_: number)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return false
	end

	if not rivet_top.alive(player) or not rivet_top.near_keeper(player) or not (table.find(rivet_top.shelf(), item) ~= nil) then
		return false
	end

	if count_ < 1 or count_ > rivet_top.Item_info(item).stack * 20 then
		return false
	end

	local cost: number = rivet_top.price(item) * count_

	if hero.gold < cost then
		remote_tell:FireClient(player, "Not enough gold")
		return false
	end

	if not rivet_top.give(player, item, count_) then
		remote_tell:FireClient(player, "Your bag is full")
		return false
	end

	hero.gold -= cost
	rivet_dirty(Hero, hero)
	return true
end

remote_buy.OnServerEvent:Connect(rivet_thread("remote `buy`", function(player, rivet_n, rivet_b)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_buy_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_ok, item, count_ = rivet_unpack.buy(rivet_b)

	if not rivet_ok then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 9, rivet_b
	rivet_answer(player, rivet_n, true, buy(player, item, count_))
end, true, rivet_unanswered, 9))

rivet_said[9] = {"buy", rivet_unpack.buy, {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}, "v"}

local function sell(player, place: number, count_: number)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return false
	end

	if not rivet_top.alive(player) or not rivet_top.near_keeper(player) or place < 1 or place > #hero.bag then
		return false
	end

	local stack: {any} = hero.bag[place] or rivet_past_end(hero.bag, place)
	local stack_count_: number = stack.count
	local sold: number = math.clamp(count_, 1, stack_count_)
	stack.count = stack_count_ - sold
	rivet_dirty(Hero)

	if stack.count == 0 then
		rivet_list_remove(hero.bag, place)
		rivet_dirty(Hero, hero)
	end

	hero.gold += rivet_top.Item_info(stack.item).sell * sold
	rivet_dirty(Hero, hero)
	return true
end

remote_sell.OnServerEvent:Connect(rivet_thread("remote `sell`", function(player, rivet_n, rivet_b)
	if type(rivet_n) ~= "number" then
		return
	end

	if not remote_sell_limit(player) then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_ok, place, count_ = rivet_unpack.sell(rivet_b)

	if not rivet_ok then
		rivet_answer(player, rivet_n)
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 10, rivet_b
	rivet_answer(player, rivet_n, true, sell(player, place, count_))
end, true, rivet_unanswered, 10))

rivet_said[10] = {"sell", rivet_unpack.sell, "v", "v"}
rivet_top.dice__ = Random.new()

function rivet_top.Skill_info(self: number)
	if self == 0 then
		return {name = "Regeneration", about = "Heals every player near you.", mana = 5, cooldown = 10, windup = 1, radius = 10}
	else
		return {name = "Ground Slam", about = "Strikes every monster around you.", mana = 10, cooldown = 15, windup = 0.5, radius = 15 * rivet_top.grown()}
	end
end

function rivet_top.grown()
	return 1.2
end

@native function rivet_top.healing()
	return 5 * rivet_top.grown()
end

function rivet_top.begin(player, skill: number)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return false
	end

	local casting: {any} = Casting.of[player]

	if casting == nil then
		return false
	end

	local info: {any} = rivet_top.Skill_info(skill)

	if not rivet_top.alive(player) or vitals.fallen or casting.busy or casting.cooling[skill] ~= nil or vitals.mana < info.mana then
		return false
	end

	vitals.mana -= info.mana
	rivet_dirty(Vitals, vitals)
	casting.busy = true
	casting.cooling[skill] = true
	rivet_dirty(Casting, casting)
	vitals.still = true
	rivet_top.refresh(player)

	task.delay(info.cooldown, rivet_thread("`after` at skills.rivet:96", function()
		casting.cooling[skill] = nil
		rivet_dirty(Casting, casting)
	end, true))

	return true
end

function rivet_top.finish(player)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local casting: {any} = Casting.of[player]

	if casting == nil then
		return
	end

	casting.busy = false
	vitals.still = false
	rivet_top.refresh(player)
end

@native function rivet_top.show_near(at: vector, skill: number, radius: number)
	for _, player in rivet_playing() do
		local root
		local it________________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

		if it________________________ ~= nil then
			root = rivet_child_sure(it________________________, "HumanoidRootPart")
		else
			root = nil
		end

		if root == nil then
			continue
		end

		if vector.magnitude(root.Position - at) <= 100 then
			local _86 = buffer.create(21)
			buffer.writeu8(_86, 0, skill)
			local _87 = at
			buffer.writef32(_86, 1, _87.X)
			buffer.writef32(_86, 5, _87.Y)
			buffer.writef32(_86, 9, _87.Z)
			buffer.writef64(_86, 13, radius)
			remote_cast_seen:FireClient(player, _86)
		end
	end
end

@native function rivet_top.regenerate(player)
	local root
	local it_________________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it_________________________ ~= nil then
		root = rivet_child_sure(it_________________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local at: vector = root.Position
	local info: {any} = rivet_top.Skill_info(0)

	for _, other in rivet_playing() do
		local them
		local it__________________________ = rivet_as_kids(other.Character, rivet_kids_Character, false)

		if it__________________________ ~= nil then
			them = rivet_child_sure(it__________________________, "HumanoidRootPart")
		else
			them = nil
		end

		if them == nil then
			continue
		end

		local humanoid
		local it___________________________ = rivet_as_kids(other.Character, rivet_kids_Character, false)

		if it___________________________ ~= nil then
			humanoid = rivet_child_sure(it___________________________, "Humanoid")
		else
			humanoid = nil
		end

		if humanoid == nil then
			continue
		end

		if humanoid.Health > 0 and vector.magnitude(them.Position - at) <= info.radius then
			humanoid.Health = math.min(humanoid.Health + rivet_top.healing(), humanoid.MaxHealth)
		end
	end

	rivet_top.show_near(at, 0, info.radius)
end

@native function rivet_top.slam(player)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	local root
	local it____________________________ = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it____________________________ ~= nil then
		root = rivet_child_sure(it____________________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local at: vector = root.Position - Vector3.new(0, 3, 0)
	local radius: number = rivet_top.Skill_info(1).radius
	local stats: {any} = vitals.stats
	vitals.fought = workspace:GetServerTimeNow()

	for _, foe in rivet_tagged("Foe", "Part") do
		local way: vector = foe.Position - at
		local side: number = vector.magnitude(Vector3.new(way.X, 0, way.Z)) - foe.Size.X / 2
		local up: number = math.abs(way.Y) - foe.Size.Y / 2

		if rivet_Foe_health(foe) > 0 and side <= radius and up <= radius / 2 then
			local brain: {any} = rivet_top.brain_of(foe)

			if brain == nil then
				continue
			end

			local hit: {any} = rivet_top.blow(stats.damage, brain.defense, stats.str, stats.critical_chance, 0, rivet_top.dice__:NextNumber(), 1)
			rivet_top.hurt_foe(brain, hit.damage, player, hit.critical)
		end
	end

	rivet_top.show_near(at, 1, radius)
end

input_Cast.regenerate.Pressed:Connect(rivet_thread("`on` at skills.rivet:198", function(player)
	if not rivet_top.begin(player, 0) then
		return
	end

	task.delay(rivet_top.Skill_info(0).windup, rivet_thread("`after` at skills.rivet:203", function()
		rivet_top.finish(player)

		if rivet_top.alive(player) then
			rivet_top.regenerate(player)
		end
	end, true))
end, true, nil, 15))

input_Cast.slam.Pressed:Connect(rivet_thread("`on` at skills.rivet:212", function(player)
	if not rivet_top.begin(player, 1) then
		return
	end

	task.delay(rivet_top.Skill_info(1).windup, rivet_thread("`after` at skills.rivet:217", function()
		rivet_top.finish(player)

		if rivet_top.alive(player) then
			rivet_top.slam(player)
		end
	end, true))
end, true, nil, 16))

function rivet_top.language_of_locale(locale: string)
	local id: string = string.lower(locale)

	if id == "zh-cn" or string.sub(id, 1, 6) == "zh-cn-" then
		return 7
	end

	if id == "zh-hans" or string.sub(id, 1, 8) == "zh-hans-" then
		return 7
	end

	if id == "zh-sg" or string.sub(id, 1, 6) == "zh-sg-" then
		return 7
	end

	if id == "zh-tw" or string.sub(id, 1, 6) == "zh-tw-" then
		return 8
	end

	if id == "zh-hant" or string.sub(id, 1, 8) == "zh-hant-" then
		return 8
	end

	if id == "zh-hk" or string.sub(id, 1, 6) == "zh-hk-" then
		return 8
	end

	if id == "zh-mo" or string.sub(id, 1, 6) == "zh-mo-" then
		return 8
	end

	local head: string = string.match(id, "^%a+") or ""

	if head == "sq" then
		return 0
	elseif head == "ar" then
		return 1
	elseif head == "bn" then
		return 2
	elseif head == "nb" or head == "no" then
		return 3
	elseif head == "bs" then
		return 4
	elseif head == "bg" then
		return 5
	elseif head == "my" then
		return 6
	elseif head == "zh" then
		return 7
	elseif head == "hr" then
		return 9
	elseif head == "cs" then
		return 10
	elseif head == "da" then
		return 11
	elseif head == "nl" then
		return 12
	elseif head == "en" then
		return 13
	elseif head == "et" then
		return 14
	elseif head == "fil" or head == "tl" then
		return 15
	elseif head == "fi" then
		return 16
	elseif head == "fr" then
		return 17
	elseif head == "ka" then
		return 18
	elseif head == "de" then
		return 19
	elseif head == "el" then
		return 20
	elseif head == "hi" then
		return 21
	elseif head == "hu" then
		return 22
	elseif head == "id" then
		return 23
	elseif head == "it" then
		return 24
	elseif head == "ja" then
		return 25
	elseif head == "kk" then
		return 26
	elseif head == "km" then
		return 27
	elseif head == "ko" then
		return 28
	elseif head == "lv" then
		return 29
	elseif head == "lt" then
		return 30
	elseif head == "ms" then
		return 31
	elseif head == "pl" then
		return 32
	elseif head == "pt" then
		return 33
	elseif head == "ro" then
		return 34
	elseif head == "ru" then
		return 35
	elseif head == "sr" then
		return 36
	elseif head == "si" then
		return 37
	elseif head == "sk" then
		return 38
	elseif head == "sl" then
		return 39
	elseif head == "es" then
		return 40
	elseif head == "sv" then
		return 41
	elseif head == "th" then
		return 42
	elseif head == "tr" then
		return 43
	elseif head == "uk" then
		return 44
	elseif head == "vi" then
		return 45
	else
		return nil
	end
end

function rivet_top.plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 or language == 3 or language == 5 or language == 11 or language == 18 or language == 20 or language == 22 or language == 26 or language == 43 then
		return if i == 1 then 1 else 5
	elseif language == 1 then
		return if i == 0 then 0 else if i == 1 then 1 else if i == 2 then 2 else if i % 100 >= 3 and i % 100 <= 10 then 3 else if i % 100 >= 11 and i % 100 <= 99 then 4 else 5
	elseif language == 2 or language == 21 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 4 or language == 9 or language == 36 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else 5
	elseif language == 10 or language == 38 then
		return if i == 1 then 1 else if i >= 2 and i <= 4 then 3 else 5
	elseif language == 12 or language == 13 or language == 14 or language == 16 or language == 19 or language == 41 then
		return if i == 1 then 1 else 5
	elseif language == 15 then
		return if i == 1 or i == 2 or i == 3 or i % 10 ~= 4 and i % 10 ~= 6 and i % 10 ~= 9 then 1 else 5
	elseif language == 17 then
		return if i == 0 or i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 24 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 29 then
		return if i % 10 == 0 or i % 100 >= 11 and i % 100 <= 19 then 0 else if i % 10 == 1 and i % 100 ~= 11 then 1 else 5
	elseif language == 30 then
		return if i % 10 == 1 and not (i % 100 >= 11 and i % 100 <= 19) then 1 else if i % 10 >= 2 and i % 10 <= 9 and not (i % 100 >= 11 and i % 100 <= 19) then 3 else 5
	elseif language == 32 then
		return if i == 1 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i ~= 1 and i % 10 >= 0 and i % 10 <= 1 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 12 and i % 100 <= 14 then 4 else 5
	elseif language == 33 then
		return if i >= 0 and i <= 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	elseif language == 34 then
		return if i == 1 then 1 else if i == 0 or i ~= 1 and i % 100 >= 1 and i % 100 <= 19 then 3 else 5
	elseif language == 35 or language == 44 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 >= 2 and i % 10 <= 4 and not (i % 100 >= 12 and i % 100 <= 14) then 3 else if i % 10 == 0 or i % 10 >= 5 and i % 10 <= 9 or i % 100 >= 11 and i % 100 <= 14 then 4 else 5
	elseif language == 37 then
		return if i == 0 or i == 1 then 1 else 5
	elseif language == 39 then
		return if i % 100 == 1 then 1 else if i % 100 == 2 then 2 else if i % 100 >= 3 and i % 100 <= 4 then 3 else 5
	elseif language == 40 then
		return if i == 1 then 1 else if i ~= 0 and i % 1000000 == 0 then 4 else 5
	else
		return 5
	end
end

function rivet_top.ordinal_plural_of(n: number, language: number)
	local i: number = math.abs(n)

	if language == 0 then
		return if i == 1 then 1 else if i % 10 == 4 and i % 100 ~= 14 then 4 else 5
	elseif language == 2 then
		return if i == 1 or i == 5 or i == 7 or i == 8 or i == 9 or i == 10 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 13 then
		return if i % 10 == 1 and i % 100 ~= 11 then 1 else if i % 10 == 2 and i % 100 ~= 12 then 2 else if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	elseif language == 15 or language == 17 or language == 31 or language == 34 or language == 45 then
		return if i == 1 then 1 else 5
	elseif language == 18 then
		return if i == 1 then 1 else if i == 0 or (i % 100 >= 2 and i % 100 <= 20 or i % 100 == 40 or i % 100 == 60 or i % 100 == 80) then 4 else 5
	elseif language == 21 then
		return if i == 1 then 1 else if i == 2 or i == 3 then 2 else if i == 4 then 3 else if i == 6 then 4 else 5
	elseif language == 22 then
		return if i == 1 or i == 5 then 1 else 5
	elseif language == 24 then
		return if i == 11 or i == 8 or i == 80 or i == 800 then 4 else 5
	elseif language == 26 then
		return if i % 10 == 6 or i % 10 == 9 or i % 10 == 0 and i ~= 0 then 4 else 5
	elseif language == 41 then
		return if (i % 10 == 1 or i % 10 == 2) and i % 100 ~= 11 and i % 100 ~= 12 then 1 else 5
	elseif language == 44 then
		return if i % 10 == 3 and i % 100 ~= 13 then 3 else 5
	else
		return 5
	end
end

function rivet_top.decimal_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return "."
	else
		return ","
	end
end

function rivet_top.group_sign(language: number)
	if language == 1 or language == 2 or language == 6 or language == 7 or language == 8 or language == 13 or language == 15 or language == 21 or language == 25 or language == 27 or language == 28 or language == 31 or language == 37 or language == 42 then
		return ","
	elseif language == 4 or language == 9 or language == 11 or language == 12 or language == 19 or language == 20 or language == 23 or language == 24 or language == 33 or language == 34 or language == 36 or language == 39 or language == 40 or language == 43 or language == 45 then
		return "."
	elseif language == 17 then
		return utf8.char(8239)
	else
		return utf8.char(160)
	end
end

function rivet_top.grouping(language: number)
	if language == 0 or language == 5 or language == 14 or language == 18 or language == 22 or language == 24 or language == 29 or language == 32 or language == 39 or language == 40 then
		return 3, 3, 5
	elseif language == 2 or language == 21 then
		return 3, 2, 4
	else
		return 3, 3, 4
	end
end

function rivet_top.list_two(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 or language == 38 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return " at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return " और "
	elseif language == 22 then
		return " és "
	elseif language == 23 or language == 31 then
		return " dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return " және "
	elseif language == 27 then
		return " និង" .. utf8.char(8203)
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return " සහ "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return "และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

function rivet_top.list_more(language: number)
	if language == 1 then
		return " و"
	elseif language == 6 then
		return " - "
	elseif language == 7 or language == 8 or language == 25 then
		return "、"
	elseif language == 42 then
		return " "
	else
		return ", "
	end
end

function rivet_top.list_last(language: number)
	if language == 0 then
		return " dhe "
	elseif language == 1 then
		return " و"
	elseif language == 2 then
		return " এবং "
	elseif language == 3 or language == 11 then
		return " og "
	elseif language == 5 or language == 35 or language == 36 then
		return " и "
	elseif language == 6 then
		return "နှင့် "
	elseif language == 7 or language == 8 then
		return "和"
	elseif language == 10 then
		return " a" .. utf8.char(160)
	elseif language == 12 then
		return " en "
	elseif language == 13 then
		return " and "
	elseif language == 14 or language == 16 then
		return " ja "
	elseif language == 15 then
		return ", at "
	elseif language == 17 then
		return " et "
	elseif language == 18 then
		return " და "
	elseif language == 19 then
		return " und "
	elseif language == 20 then
		return " και "
	elseif language == 21 then
		return ", और "
	elseif language == 22 then
		return " és "
	elseif language == 23 then
		return ", dan "
	elseif language == 24 or language == 33 then
		return " e "
	elseif language == 25 then
		return "、"
	elseif language == 26 then
		return ", "
	elseif language == 27 then
		return " និង "
	elseif language == 28 then
		return " 및 "
	elseif language == 29 then
		return " un "
	elseif language == 30 then
		return " ir "
	elseif language == 31 then
		return " dan "
	elseif language == 34 then
		return " și "
	elseif language == 37 then
		return ", සහ "
	elseif language == 38 then
		return " a "
	elseif language == 39 then
		return " in "
	elseif language == 40 then
		return " y "
	elseif language == 41 then
		return " och "
	elseif language == 42 then
		return " และ"
	elseif language == 43 then
		return " ve "
	elseif language == 44 then
		return " і "
	elseif language == 45 then
		return " và "
	else
		return " i "
	end
end

function rivet_top.ordinal_parts(place: number, language: number)
	if language == 1 or language == 20 or language == 35 then
		return "", ""
	elseif language == 7 or language == 8 or language == 25 then
		return "第", ""
	elseif language == 12 then
		return "", "e"
	elseif language == 13 then
		local after: string

		if place == 1 then
			after = "st"
		elseif place == 2 then
			after = "nd"
		elseif place == 3 then
			after = "rd"
		else
			after = "th"
		end

		return "", after
	elseif language == 15 then
		return "ika", ""
	elseif language == 17 then
		local after: string

		if place == 1 then
			after = "er"
		else
			after = "e"
		end

		return "", after
	elseif language == 21 then
		local after: string

		if place == 1 then
			after = "ला"
		elseif place == 2 then
			after = "रा"
		elseif place == 3 then
			after = "था"
		elseif place == 4 then
			after = "ठा"
		else
			after = "वाँ"
		end

		return "", after
	elseif language == 23 then
		return "ke-", ""
	elseif language == 26 then
		local after: string

		if place == 4 then
			after = "-шы"
		else
			after = "-ші"
		end

		return "", after
	elseif language == 27 then
		return "ទី", ""
	elseif language == 28 then
		return "", "번째"
	elseif language == 33 then
		return "", "º"
	elseif language == 34 then
		return "", "a"
	elseif language == 40 then
		return "", ".º"
	elseif language == 41 then
		local after: string

		if place == 1 then
			after = ":a"
		else
			after = ":e"
		end

		return "", after
	elseif language == 42 then
		return "ที่" .. utf8.char(160), ""
	elseif language == 44 then
		local after: string

		if place == 3 then
			after = "-ій"
		else
			after = "-ий"
		end

		return "", after
	elseif language == 45 then
		return "thứ ", ""
	else
		return nil
	end
end

function rivet_top.suffix(step: number)
	if step == 1 then
		return "K"
	elseif step == 2 then
		return "M"
	elseif step == 3 then
		return "B"
	elseif step == 4 then
		return "T"
	elseif step == 5 then
		return "Qd"
	elseif step == 6 then
		return "Qn"
	elseif step == 7 then
		return "Sx"
	elseif step == 8 then
		return "Sp"
	elseif step == 9 then
		return "Oc"
	elseif step == 10 then
		return "No"
	else
		return "Dc"
	end
end

@native function rivet_top.commas(digits: string, language: number)
	local first: number, rest: number, least: number = rivet_top.grouping(language)
	local size: number = string.len(digits)

	if size < least then
		return digits
	end

	local sign: string = rivet_top.group_sign(language)
	local text: string = string.sub(digits, size - first + 1)
	local at: number = size - first

	while at > 0 do
		local from: number = math.max(at - rest + 1, 1)
		text = string.sub(digits, from, at) .. sign .. text
		at = from - 1
	end

	return text
end

function rivet_top.grouped(n: number, places: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local text: string = string.format(`%.{places}f`, math.abs(n))
	local _88 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _88[1], _88[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _89 = math.floor(math.abs(n))
	if _89 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _89)
	local sign: string = if n <= -1 then "-" else ""
	local size: number = string.len(digits)

	if size <= 3 then
		return sign .. digits
	end

	local step: number = math.min((size - 1) // 3, 11)
	local head: number = size - step * 3
	local shown: string = string.sub(digits, 1, math.max(head, 3))
	local after: string = string.sub(shown, head + 1)

	while string.sub(after, -1) == "0" do
		after = string.sub(after, 1, -2)
	end

	local point: string = if after == "" then "" else rivet_top.decimal_sign(language) .. after
	return sign .. string.sub(shown, 1, head) .. point .. rivet_top.suffix(step)
end

function rivet_top.count(n: number, one: string, many: string?, language: number)
	if rivet_top.plural_of(n, language) == 1 then
		return rivet_top.grouped(n, 0, language) .. " " .. one
	end

	return rivet_top.grouped(n, 0, language) .. " " .. (many or one .. "s")
end

function rivet_top.plural(n: number, language: number)
	return rivet_top.plural_of(n, language)
end

function rivet_top.ordinal(n: number, language: number)
	local number: string = rivet_top.grouped(n, 0, language)
	local _90 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _90[1], _90[2]
	return before .. number .. after
end

function rivet_top.listed(names: {any}, language: number)
	local names_len: number = #names

	if names_len == 0 then
		return ""
	end

	if names_len == 1 then
		return names[1]
	end

	if names_len == 2 then
		return names[1] .. rivet_top.list_two(language) .. names[2]
	end

	return table.concat(rivet_sub_list(names, 1, names_len - 1), rivet_top.list_more(language)) .. rivet_top.list_last(language) .. names[names_len]
end

function rivet_top.language_of(player)
	return rivet_top.language_of_locale(player.LocaleId) or 13
end

rivet_top.PANEL = Color3.fromRGB(34, 30, 40)
rivet_top.EDGE = Color3.fromRGB(90, 80, 100)
rivet_top.LIGHT = Color3.fromRGB(240, 236, 228)
rivet_top.DIM = Color3.fromRGB(160, 152, 140)
rivet_top.HEALTH = Color3.fromRGB(214, 52, 48)
rivet_top.MANA = Color3.fromRGB(60, 120, 230)
rivet_top.EXP = Color3.fromRGB(240, 200, 60)
rivet_top.GOLD = Color3.fromRGB(255, 210, 60)
rivet_top.STAMINA = Color3.fromRGB(46, 153, 46)
rivet_top.TIRED = Color3.fromRGB(255, 255, 127)
rivet_top.GROUND = Color3.fromRGB(96, 150, 72)
rivet_top.PATH = Color3.fromRGB(176, 150, 104)
rivet_top.WOOD = Color3.fromRGB(124, 86, 56)
rivet_top.ROOF = Color3.fromRGB(170, 64, 52)
rivet_top.STEM = Color3.fromRGB(236, 226, 200)
rivet_top.CAP = Color3.fromRGB(196, 58, 52)

function rivet_top.house(at: vector, turn: number)
	local model___ = Instance.new("Model")
	model___.Name = "House"
	local walls = Instance.new("Part")
	walls.Name = "Walls"
	walls.Size = Vector3.new(16, 10, 14)
	walls.CFrame = CFrame.new(at + Vector3.new(0, 5, 0)) * CFrame.Angles(0, math.rad(turn), 0)
	walls.Color = rivet_top.WOOD
	walls.Material = Enum.Material.WoodPlanks
	walls.Anchored = true
	walls.Parent = model___

	do
		local _91 = Instance.new("Part")
		_91.Name = "Roof"
		_91.Size = Vector3.new(18, 4, 16)
		_91.CFrame = walls.CFrame * CFrame.new(0, 7, 0)
		_91.Color = rivet_top.ROOF
		_91.Material = Enum.Material.Slate
		_91.Anchored = true
		_91.Parent = model___
	end

	do
		local _92 = Instance.new("Part")
		_92.Name = "Door"
		_92.Size = Vector3.new(4, 7, 0.4)
		_92.CFrame = walls.CFrame * CFrame.new(0, -1.5, -7.1)
		_92.Color = Color3.fromRGB(80, 54, 36)
		_92.Material = Enum.Material.Wood
		_92.Anchored = true
		_92.Parent = model___
	end

	return model___
end

function rivet_top.mushroom(at: vector, tall: number)
	local model____ = Instance.new("Model")
	model____.Name = "Mushroom"

	do
		do
			local _93 = Instance.new("Part")
			_93.Name = "Stem"
			_93.Shape = Enum.PartType.Cylinder
			_93.Size = Vector3.new(tall, tall / 5, tall / 5)
			_93.CFrame = CFrame.new(at + Vector3.new(0, tall / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_93.Color = rivet_top.STEM
			_93.Material = Enum.Material.SmoothPlastic
			_93.Anchored = true
			_93.Parent = model____
		end

		do
			local _94 = Instance.new("Part")
			_94.Name = "Cap"
			_94.Shape = Enum.PartType.Ball
			_94.Size = Vector3.new(tall, tall / 2, tall)
			_94.CFrame = CFrame.new(at + Vector3.new(0, tall, 0))
			_94.Color = rivet_top.CAP
			_94.Material = Enum.Material.SmoothPlastic
			_94.Anchored = true
			_94.Parent = model____
		end
	end

	return model____
end

function rivet_top.stall(at: vector)
	local model_____ = Instance.new("Model")
	model_____.Name = "Stall"

	do
		local _95 = Instance.new("Part")
		_95.Name = "Counter"
		_95.Size = Vector3.new(10, 3.5, 3)
		_95.CFrame = CFrame.new(at + Vector3.new(0, 1.75, 0))
		_95.Color = rivet_top.WOOD
		_95.Material = Enum.Material.WoodPlanks
		_95.Anchored = true
		_95.Parent = model_____
	end

	do
		local _96 = Instance.new("Part")
		_96.Name = "Awning"
		_96.Size = Vector3.new(12, 0.6, 8)
		_96.CFrame = CFrame.new(at + Vector3.new(0, 8, 2))
		_96.Color = rivet_top.CAP
		_96.Material = Enum.Material.Fabric
		_96.Anchored = true
		_96.Parent = model_____
	end

	local keeper = Instance.new("Part")
	keeper.Name = "Shopkeeper"
	keeper.Size = Vector3.new(2, 5, 1.5)
	keeper.CFrame = CFrame.new(at + Vector3.new(0, 2.5, 3))
	keeper.Color = Color3.fromRGB(70, 110, 160)
	keeper.Material = Enum.Material.SmoothPlastic
	keeper.Anchored = true

	do
		do
			local _97 = Instance.new("Part")
			_97.Name = "Head"
			_97.Shape = Enum.PartType.Ball
			_97.Size = Vector3.new(1.6, 1.6, 1.6)
			_97.CFrame = CFrame.new(at + Vector3.new(0, 5.8, 3))
			_97.Color = Color3.fromRGB(240, 200, 160)
			_97.Material = Enum.Material.SmoothPlastic
			_97.Anchored = true
			_97.Parent = keeper
		end
	end

	keeper.Parent = model_____
	rivet_tag(keeper, "Keeper", "name", "Shopkeeper")
	return model_____
end

function rivet_top.region(name: string, at: vector, size: vector, kind: number, count_: number)
	local _98 = Instance.new("Part")
	_98.Name = name
	_98.Size = size
	_98.CFrame = CFrame.new(at)
	_98.Transparency = 1
	_98.Anchored = true
	_98.CanCollide = false
	_98.CanQuery = false
	_98.CanTouch = false
	return rivet_tag(_98, "Spawns", "kind", rivet_names_Kind[kind + 1], "count", count_)
end

function rivet_top.build_world()
	Lighting.ClockTime = 10
	local folder = Instance.new("Folder")
	folder.Name = "World"

	do
		do
			local _99 = Instance.new("Part")
			_99.Name = "Ground"
			_99.Size = Vector3.new(600, 4, 600)
			_99.CFrame = CFrame.new(0, -2, -150)
			_99.Color = rivet_top.GROUND
			_99.Material = Enum.Material.Grass
			_99.Anchored = true
			_99.Parent = folder
		end

		do
			local _100 = Instance.new("Part")
			_100.Name = "Road"
			_100.Size = Vector3.new(14, 0.2, 300)
			_100.CFrame = CFrame.new(0, 0.1, -120)
			_100.Color = rivet_top.PATH
			_100.Material = Enum.Material.Ground
			_100.Anchored = true
			_100.Parent = folder
		end

		do
			local _101 = Instance.new("SpawnLocation")
			_101.Name = "Mushtown"
			_101.Size = Vector3.new(12, 1, 12)
			_101.CFrame = CFrame.new(rivet_top.TOWN_SPAWN - Vector3.new(0, 3.5, 0))
			_101.Color = rivet_top.PATH
			_101.Material = Enum.Material.Cobblestone
			_101.Anchored = true
			_101.Duration = 0
			_101.Parent = folder
		end

		local model______ = Instance.new("Model")
		model______.Name = "Mushtown"

		do
			rivet_top.house(Vector3.new(-30, 0, 10), 90).Parent = model______
			rivet_top.house(Vector3.new(30, 0, 10), -90).Parent = model______
			rivet_top.house(Vector3.new(-30, 0, 40), 90).Parent = model______
			rivet_top.house(Vector3.new(30, 0, 40), -90).Parent = model______
			rivet_top.house(Vector3.new(0, 0, 60), 180).Parent = model______
			rivet_top.stall(Vector3.new(-14, 0, 24)).Parent = model______
		end

		model______.Parent = folder
		local model_______ = Instance.new("Model")
		model_______.Name = "Forest"

		do
			do
				for i = 1, 40 do
					local x: number = i * 37 % 260 - 130
					local z: number = -60 - i * 53 % 220

					do
						if -12 > x or x > 12 then
							rivet_top.mushroom(Vector3.new(x, 0, z), 10 + i * 7 % 14).Parent = model_______
						end
					end
				end
			end
		end

		model_______.Parent = folder
		local folder_ = Instance.new("Folder")
		folder_.Name = "Spawns"

		do
			rivet_top.region("Baby Shrooms", Vector3.new(-50, 4, -90), Vector3.new(60, 8, 50), 0, 8)
			rivet_top.region("Chickens", Vector3.new(50, 4, -90), Vector3.new(50, 8, 50), 3, 5)
			rivet_top.region("Shrooms", Vector3.new(-50, 4, -170), Vector3.new(70, 8, 60), 1, 8)
			rivet_top.region("Elder Shrooms", Vector3.new(40, 4, -220), Vector3.new(70, 8, 60), 2, 5)
			rivet_top.region("Dummies", Vector3.new(20, 4, 25), Vector3.new(8, 8, 8), 4, 1)
		end

		folder_.Parent = folder
	end

	folder.Parent = workspace
end

local _102 = rivet_thread("`every` at world.rivet:192", function()
	Lighting.ClockTime = (Lighting.ClockTime + 0.02) % 24
end, true)

rivet_top.every(1, _102, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.build_world()
rivet_saved_start({Hero})

return {
	["items"] = {
		Rarity = {
			Common = 0,
			Rare = 1,
			Legendary = 2,
		},
		Slot = {
			Weapon = 0,
			Head = 1,
			Upper = 2,
			Lower = 3,
			Offhand = 4,
			Ammo = 5,
		},
		Gear = {
			Sword = 0,
			Dagger = 1,
			Greatsword = 2,
			Bow = 3,
			Axe = 4,
			Pickaxe = 5,
			FishingRod = 6,
			Hat = 7,
			Armor = 8,
			Arrow = 9,
		},
		Stat = {
			Str = 0,
			Int = 1,
			Dex = 2,
			Vit = 3,
			Damage = 4,
			Defense = 5,
			MaxHealth = 6,
			MaxMana = 7,
			CriticalStrikeChance = 8,
			Jump = 9,
			Stamina = 10,
			Woodcutting = 11,
			Mining = 12,
			Luck = 13,
		},
		Effect = {
			usable = rivet_top.Effect_usable,
		},
		Item = {
			ArmorScroll = 0,
			HeadgearScroll = 1,
			WeaponScroll = 2,
			RedApple = 3,
			Arrow = 4,
			ChickenEgg = 5,
			ChickenFeather = 6,
			ChickenLeg = 7,
			Mushcoin = 8,
			CopperAxe = 9,
			CopperOre = 10,
			CopperPickaxe = 11,
			CopperSword = 12,
			Fish = 13,
			FryingPan = 14,
			RedPotion = 15,
			HogHeaddress = 16,
			HogMeat = 17,
			HogTuskDagger = 18,
			IronOre = 19,
			InkAndQuill = 20,
			NameTag = 21,
			LeatherTunic = 22,
			BluePotion = 23,
			Megaphone = 24,
			ElderBeard = 25,
			MushroomHat = 26,
			RedMushroom = 27,
			MushroomSoup = 28,
			MushroomSpore = 29,
			OakAxe = 30,
			OakPickaxe = 31,
			OakPolearm = 32,
			OakWood = 33,
			Pear = 34,
			RuneMushtown = 35,
			RuneNilgarf = 36,
			RustyDagger = 37,
			OakShoulderPads = 38,
			PotsAndPans = 39,
			Stick = 40,
			StoneAxe = 41,
			StonePickaxe = 42,
			Stone = 43,
			OakBow = 44,
			OakClub = 45,
			OakDagger = 46,
			OldFishingRod = 47,
			OakSword = 48,
			WornBoots = 49,
			YellowPufferfish = 50,
			info = rivet_top.Item_info,
		},
	},
	["stats"] = {
		stats_of = rivet_top.stats_of,
		blow = rivet_top.blow,
	},
	["levels"] = {
		exp_for_level = rivet_top.exp_for_level,
		exp_to_next_level = rivet_top.exp_to_next_level,
		quest_gold = rivet_top.quest_gold,
		quest_exp = rivet_top.quest_exp,
		monster_exp = rivet_top.monster_exp,
		monster_gold = rivet_top.monster_gold,
		stat_points = rivet_top.stat_points,
	},
	["loot"] = {
		drop_loot = rivet_top.drop_loot,
		drop_on_ground = rivet_top.drop_on_ground,
	},
	["hero"] = {
		refresh = rivet_top.refresh,
		alive = rivet_top.alive,
		hurt = rivet_top.hurt,
		gain_exp = rivet_top.gain_exp,
		give = rivet_top.give,
	},
	["foes"] = {
		night = rivet_top.night,
		hurt_foe = rivet_top.hurt_foe,
		brain_of = rivet_top.brain_of,
		spawn_foe = rivet_top.spawn_foe,
		Kind = {
			BabyShroom = 0,
			Shroom = 1,
			ElderShroom = 2,
			Chicken = 3,
			Dummy = 4,
			info = rivet_top.Kind_info,
		},
		Mood = {
			Sleeping = 0,
			Idling = 1,
			Roaming = 2,
			Following = 3,
			AttackReady = 4,
			Attacking = 5,
			Resting = 6,
			Dead = 7,
		},
	},
	["fight"] = {},
	["moves"] = {
		breathe = rivet_top.breathe,
	},
	["shop"] = {
		shelf = rivet_top.shelf,
		price = rivet_top.price,
	},
	["skills"] = {
		regenerate = rivet_top.regenerate,
		slam = rivet_top.slam,
		Skill = {
			Regeneration = 0,
			GroundSlam = 1,
			info = rivet_top.Skill_info,
		},
	},
	["world"] = {
		build_world = rivet_top.build_world,
	},
}
