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
	local map, files, shift = "1 0 2958 1270 2971 0 3057 1300 3067 0 3070 3929 3086 49 3087 63 3090 64 3091 63 3092 65 3093 63 3094 49 3096 243 3097 297 3098 298 3099 297 3100 307 3101 297 3102 316 3103 297 3104 325 3105 297 3106 334 3107 297 3108 344 3109 297 3110 352 3111 297 3112 360 3113 297 3114 369 3115 297 3116 376 3117 297 3118 388 3119 297 3120 396 3121 297 3122 408 3123 297 3124 420 3125 297 3126 429 3127 297 3128 441 3129 297 3130 450 3131 297 3132 460 3133 297 3134 469 3135 297 3136 483 3137 297 3138 491 3139 297 3140 500 3141 297 3142 509 3143 297 3144 520 3145 297 3146 529 3147 297 3148 539 3149 297 3150 547 3151 297 3152 559 3153 297 3154 566 3155 297 3156 575 3157 297 3158 583 3159 297 3160 595 3161 297 3162 607 3163 297 3164 619 3165 297 3166 627 3167 297 3168 636 3169 297 3170 645 3171 297 3172 654 3173 297 3174 667 3175 297 3176 678 3177 297 3178 689 3179 297 3180 701 3181 297 3182 713 3183 297 3184 725 3185 297 3186 733 3187 297 3188 745 3189 297 3190 757 3191 297 3192 770 3193 297 3194 781 3195 297 3196 793 3197 297 3198 804 3199 297 3200 243 3202 854 3203 855 3205 857 3206 858 3209 861 3210 862 3213 865 3214 866 3215 867 3217 869 3218 870 3220 872 3221 873 3224 876 3225 878 3226 879 3228 881 3231 883 3235 887 3238 888 3241 889 3243 891 3247 895 3248 896 3249 897 3250 898 3251 900 3259 898 3261 925 3262 934 3266 936 3267 937 3268 938 3271 941 3272 942 3273 943 3276 946 3277 947 3278 946 3280 992 3281 993 3282 992 3284 996 3285 997 3286 996 3288 1000 3289 1001 3292 1000 3294 1004 3295 1005 3296 1004 3298 1008 3299 1009 3300 1010 3301 1009 3303 1013 3304 1014 3305 1013 3307 1017 3308 1018 3309 1017 3311 1072 3312 1075 3316 1077 3317 1078 3318 1079 3319 1078 3320 1080 3321 1078 3322 1081 3323 1078 3324 1077 3326 1086 3327 1087 3328 1089 3329 1091 3330 1092 3331 1093 3332 1094 3333 1095 3334 1096 3335 1097 3336 1089 3337 1103 3339 1105 3340 1106 3343 1109 3344 1110 3345 1111 3349 1115 3350 1116 3367 1117 3371 1122 3372 1123 3373 1124 3377 1127 3378 1129 3394 1130 3407 1132 3408 1133 3411 1136 3412 1133 3414 1128 3436 1140 3437 1141 3438 1142 3439 1143 3441 1145 3442 1146 3445 1149 3448 1150 3454 1151 3467 1152 3470 1153 3472 1154 3474 1156 3476 1158 3477 1159 3480 1162 3482 1163 3484 1165 3485 1166 3502 1167 3505 1170 3506 1167 3508 1233 3509 1234 3510 1235 3513 1238 3514 1239 3515 1240 3517 1242 3518 1243 3519 1244 3520 1245 3525 1256 3527 1270 3528 1282 3530 1284 3531 1285 3534 1288 3535 1285 3537 1270 3547 1271 3560 1319 3561 1320 3567 1321 3573 1322 3575 1324 3576 1325 3580 1328 3583 1329 3585 1330 3598 1331 3599 1332 3600 1333 3601 1334 3604 1337 3605 1338 3621 1337 3623 1341 3624 1342 3630 1343 3643 1344 3644 1345 3647 1348 3648 1349 3654 1351 3655 1352 3658 1355 3661 1357 3662 1358 3665 1359 3668 1360 3669 1361 3670 1363 3680 1364 3681 1365 3686 1371 3687 1372 3693 1373 3694 1374 3697 1376 3698 1377 3699 1378 3703 1382 3704 1383 3707 1386 3709 1388 3710 1389 3711 1390 3713 1391 3715 1392 3719 1396 3720 1397 3721 1398 3723 1399 3726 1402 3727 1399 3729 1406 3730 1407 3731 1408 3734 1411 3735 1412 3738 1414 3739 1415 3743 1418 3744 1415 3746 1421 3768 1423 3774 1425 3775 1426 3778 1429 3779 1430 3782 1433 3785 1434 3788 1422 3791 1437 3814 1439 3820 1441 3821 1442 3824 1445 3825 1446 3826 1447 3832 1449 3835 1450 3836 1451 3839 1454 3840 1456 3843 1457 3846 1460 3848 1461 3851 1438 3854 1464 3876 1466 3882 1467 3888 1469 3889 1470 3890 1471 3893 1474 3895 1475 3898 1465 3901 1478 3924 1480 3930 1481 3936 1482 3949 1484 3950 1485 3953 1488 3954 1489 3957 1492 3958 1493 3964 1495 3969 1497 3970 1498 3973 1501 3974 1502 3977 1505 3978 1506 3982 1509 3983 1510 3984 1511 3987 1514 3989 1516 3990 1517 3995 1521 3996 1522 3997 1523 4000 1526 4006 1528 4009 1531 4010 1532 4013 1479 4016 1535 4039 1537 4045 1538 4058 1540 4059 1541 4062 1544 4063 1545 4066 1536 4069 1549 4070 1551 4073 1550 4085 1554 4086 1555 4092 1556 4098 1558 4099 1559 4102 1562 4104 1563 4109 1564 4110 1565 4112 1566 4114 1567 4117 1608 4119 1610 4120 1611 4123 1614 4124 1615 4130 1616 4133 1618 4134 1619 4135 1620 4136 1621 4137 1622 4138 1623 4139 1624 4140 1625 4141 1626 4142 1627 4144 1630 4145 1631 4149 1635 4150 1636 4151 1637 4156 1642 4157 1643 4163 1644 4169 1645 4170 1646 4172 1647 4175 1649 4176 1650 4177 1652 4180 1653 4184 1657 4185 1658 4191 1661 4192 1662 4193 1663 4196 1666 4200 1672 4201 1673 4202 1674 4208 1675 4221 1677 4222 1678 4225 1681 4226 1682 4229 1683 4246 1685 4247 1686 4250 1689 4251 1690 4252 1691 4253 1692 4256 1693 4258 1694 4261 1695 4264 1696 4265 1697 4267 1699 4268 1700 4271 1703 4272 1704 4279 1799 4281 1803 4282 1804 4283 1805 4289 1807 4293 1816 4294 1817 4296 1819 4300 1820 4307 1821 4310 1822 4314 1826 4316 1819 4320 1829 4321 1819 4323 1834 4324 1835 4325 1836 4327 1838 4328 1839 4334 1840 4336 1842 4337 1843 4338 1844 4342 1848 4347 1849 4348 1848 4350 1867 4352 1869 4353 1870 4354 1869 4356 1873 4357 1881 4358 1882 4359 1881 4360 1901 4361 1881 4362 1922 4363 1881 4364 1947 4365 1881 4366 1964 4367 1881 4368 1873 4370 2066 4371 2067 4374 2068 4376 2070 4377 2071 4378 2070 4380 2074 4381 2075 4384 2076 4387 2079 4410 2076 4412 2083 4413 2084 4415 2086 4416 2087 4419 2088 4423 2092 4424 2088 4426 2095 4427 2096 4429 2097 4431 2099 4432 2100 4434 2102 4435 2103 4439 2107 4440 2103 4442 2111 4443 2112 4444 2114 4447 2115 4448 2116 4449 2117 4450 2118 4454 2122 4455 2123 4456 2124 4457 2125 4458 2126 4462 2130 4463 2126 4465 2133 4466 2134 4467 2135 4471 2138 4472 2139 4475 2142 4476 2143 4477 2144 4479 2146 4480 2147 4481 2148 4484 2151 4485 2152 4488 2155 4489 2156 4492 2157 4493 2158 4497 2162 4498 2163 4499 2164 4502 2167 4503 2168 4504 2169 4505 2170 4507 2171 4508 2172 4509 2173 4510 2174 4511 2175 4512 2176 4515 2178 4516 2179 4517 2180 4520 2183 4521 2184 4522 2185 4523 2186 4524 2187 4525 2186 4527 2190 4528 2191 4529 2192 4530 2193 4531 2194 4534 2197 4535 2198 4536 2199 4537 2200 4538 2201 4541 2204 4543 2206 4544 2207 4548 2211 4549 2212 4550 2213 4551 2214 4552 2215 4555 2218 4556 2219 4558 2221 4559 2222 4561 2224 4565 2228 4566 2229 4567 2230 4569 2232 4570 2233 4572 2235 4575 2238 4576 2239 4579 2242 4580 2243 4581 2245 4584 2247 4585 2248 4588 2252 4590 2254 4591 2255 4592 2256 4595 2259 4598 2260 4601 2261 4602 2262 4603 2263 4605 2265 4608 2268 4611 2272 4612 2273 4613 2274 4616 2277 4619 2278 4622 2279 4623 2280 4624 2281 4628 2285 4630 2286 4632 2287 4634 2289 4635 2290 4638 2291 4639 2292 4643 2296 4644 2297 4645 2298 4648 2301 4649 2302 4650 2303 4651 2304 4652 2305 4654 2307 4655 2308 4656 2309 4659 2313 4662 2314 4664 2316 4667 2320 4670 2321 4672 2323 4675 2327 4678 2328 4680 2330 4683 2334 4684 2335 4690 2344 4691 2345 4692 2346 4695 2349 4696 2350 4697 2351 4700 2354 4703 2355 4716 2356 4717 2357 4718 2358 4720 2359 4732 2360 4734 2358 4738 2367 4739 2368 4740 2370 4743 2371 4746 2374 4748 2375 4749 2376 4750 2377 4751 2379 4754 2380 4755 2381 4765 2382 4768 2383 4769 2384 4771 2386 4772 2387 4775 2390 4776 2391 4778 2393 4783 2398 4788 2402 4789 2403 4790 2404 4791 2405 4792 2406 4793 2407 4795 2409 4796 2410 4801 2415 4802 2416 4812 2415 4814 2421 4815 2422 4816 2423 4819 2426 4820 2427 4821 2428 4822 2429 4824 2431 4825 2432 4826 2433 4829 2436 4830 2437 4834 2441 4835 2442 4838 2445 4839 2446 4840 2447 4842 2449 4843 2450 4856 2451 4861 2454 4862 2456 4866 2457 4867 2458 4879 2459 4882 2462 4884 2464 4885 2465 4886 2466 4888 2467 4889 2468 4898 2469 4908 2471 4909 2477 4915 2483 4916 2484 4917 2485 4918 2486 4919 2487 4920 2489 4923 2490 4927 2494 4928 2490 4930 2497 4931 2498 4932 2499 4938 2500 4939 2501 4940 2502 4941 2503 4942 2504 4944 2505 4945 2506 4946 2507 4947 2508 4948 2509 4949 2510 4950 2511 4951 2512 4952 2513 4953 2514 4955 2516 4956 2517 4957 2518 4958 2519 4959 2520 4960 2521 4961 2522 4962 2523 4963 2524 4964 2525 4965 2526 4966 2527 4967 2528 4970 2531 4973 2532 4974 2533 4975 2534 4976 2535 4977 2536 4978 2537 4979 2538 4980 2539 4981 2540 4983 2542 4984 2543 4987 2546 4988 2547 4989 2549 4990 2550 4991 2551 4992 2552 4993 2553 4994 2554 4995 2555 4996 2558 4998 2560 4999 2561 5000 2562 5001 2563 5002 2564 5003 2560 5004 2567 5005 2568 5006 2569 5007 2570 5008 2567 5009 2549 5010 2574 5011 2575 5012 2577 5013 2586 5014 2605 5015 2606 5016 2605 5018 2610 5019 2611 5020 2612 5021 2613 5022 2614 5024 2616 5025 2617 5038 2619 5039 2620 5042 2623 5044 2625 5045 2626 5047 2628 5048 2629 5049 2630 5054 2635 5057 2636 5060 2637 5063 2640 5065 2642 5066 2643 5068 2645 5069 2646 5070 2647 5075 2652 5078 2653 5079 2654 5083 2658 5086 2659 5089 2662 5091 2664 5092 2665 5093 2666 5094 2667 5097 2670 5100 2673 5101 2674 5102 2675 5105 2676 5109 2680 5134 2685 5136 2687 5137 2688 5139 2690 5140 2691 5143 2694 5144 2695 5146 2697 5147 2698 5150 2701 5151 2702 5154 2705 5165 2707 5169 2708 5175 2802 5177 2815 5178 2816 5184 2818 5185 2819 5186 2818 5187 2820 5188 2818 5189 2821 5190 2818 5191 2816 5193 2827 5194 2828 5200 2829 5206 2830 5219 2832 5220 2833 5223 2836 5225 2838 5226 2839 5229 2842 5230 2843 5231 2844 5232 2845 5234 2847 5235 2848 5251 2849 5254 2850 5273 2851 5274 2852 5280 2853 5286 2854 5288 2856 5289 2857 5291 2858 5292 2859 5294 2861 5295 2862 5296 2863 5298 2865 5299 2866 5304 2871 5305 2872 5307 2874 5308 2875 5314 2876 5315 2877 5319 2882 5320 2883 5321 2884 5322 2885 5324 3087 5325 3088 5327 3090 5328 3091 5331 3094 5332 3095 5335 3098 5336 3099 5339 3102 5340 3103 5343 3106 5344 3107 5347 3110 5348 3111 5351 3114 5352 3115 5355 3118 5357 3120 5358 3121 5359 3120 5360 3122 5361 3120 5362 3123 5363 3120 5364 3124 5365 3120 5366 3125 5367 3120 5368 3126 5369 3120 5370 3127 5371 3120 5372 3128 5373 3120 5374 3129 5375 3120 5376 3130 5377 3120 5378 3131 5379 3120 5380 3132 5381 3120 5382 3133 5383 3120 5384 3134 5385 3120 5386 3135 5387 3120 5388 3136 5389 3120 5390 3137 5391 3120 5392 3138 5393 3120 5394 3139 5395 3120 5396 3140 5397 3120 5398 3141 5399 3120 5400 3142 5401 3120 5402 3143 5403 3120 5404 3144 5405 3120 5406 3145 5407 3120 5408 3146 5409 3120 5410 3147 5411 3120 5412 3148 5413 3120 5414 3149 5415 3120 5416 3150 5417 3120 5418 3151 5419 3120 5420 3152 5421 3120 5422 3153 5423 3120 5424 3154 5425 3120 5426 3155 5427 3120 5428 3156 5429 3120 5430 3157 5431 3120 5432 3158 5433 3120 5434 3159 5435 3120 5436 3160 5437 3120 5438 3161 5439 3120 5440 3162 5441 3120 5442 3163 5443 3120 5444 3164 5445 3120 5446 3165 5447 3120 5448 3166 5449 3120 5450 3118 5452 3171 5453 3172 5455 3174 5456 3176 5457 3174 5458 3183 5459 3174 5460 3198 5461 3174 5462 3205 5463 3174 5464 3214 5465 3174 5466 3223 5467 3174 5468 3230 5469 3174 5470 3237 5471 3174 5472 3246 5473 3174 5474 3255 5475 3174 5476 3264 5477 3174 5478 3273 5479 3174 5480 3284 5481 3174 5482 3293 5483 3174 5484 3302 5485 3174 5486 3313 5487 3174 5488 3320 5489 3174 5490 3331 5491 3174 5492 3339 5493 3174 5494 3172 5496 3344 5497 3345 5499 3347 5500 3349 5501 3347 5502 3358 5503 3347 5504 3371 5505 3347 5506 3382 5507 3347 5508 3389 5509 3347 5510 3398 5511 3347 5512 3411 5513 3347 5514 3418 5515 3347 5516 3425 5517 3347 5518 3432 5519 3347 5520 3439 5521 3347 5522 3445 5523 3347 5524 3345 5526 3450 5527 3451 5528 3452 5529 3451 5530 3453 5531 3451 5532 3450 5534 3458 5535 3459 5536 3460 5537 3459 5538 3461 5539 3459 5540 3462 5541 3459 5542 3463 5543 3459 5544 3458 5546 3469 5547 3470 5548 3471 5549 3470 5550 3472 5551 3470 5552 3473 5553 3470 5554 3469 5556 3478 5557 3479 5558 3480 5559 3479 5560 3481 5561 3479 5562 3482 5563 3479 5564 3483 5565 3479 5566 3484 5567 3479 5568 3485 5569 3479 5570 3486 5571 3479 5572 3487 5573 3479 5574 3488 5575 3479 5576 3489 5577 3479 5578 3490 5579 3479 5580 3491 5581 3479 5582 3492 5583 3479 5584 3493 5585 3479 5586 3494 5587 3479 5588 3495 5589 3479 5590 3496 5591 3479 5592 3497 5593 3479 5594 3498 5595 3479 5596 3499 5597 3479 5598 3500 5599 3479 5600 3501 5601 3479 5602 3502 5603 3479 5604 3503 5605 3479 5606 3504 5607 3479 5608 3505 5609 3479 5610 3506 5611 3479 5612 3507 5613 3479 5614 3508 5615 3479 5616 3509 5617 3479 5618 3510 5619 3479 5620 3511 5621 3479 5622 3512 5623 3479 5624 3513 5625 3479 5626 3514 5627 3479 5628 3515 5629 3479 5630 3478 5632 3520 5633 3521 5634 3522 5635 3521 5636 3523 5637 3521 5638 3524 5639 3521 5640 3525 5641 3521 5642 3526 5643 3521 5644 3520 5646 3531 5647 3532 5648 3533 5649 3532 5650 3534 5651 3532 5652 3535 5653 3532 5654 3536 5655 3532 5656 3537 5657 3532 5658 3538 5659 3532 5660 3539 5661 3532 5662 3540 5663 3532 5664 3541 5665 3532 5666 3542 5667 3532 5668 3543 5669 3532 5670 3544 5671 3532 5672 3545 5673 3532 5674 3546 5675 3532 5676 3547 5677 3532 5678 3548 5679 3532 5680 3549 5681 3532 5682 3550 5683 3532 5684 3551 5685 3532 5686 3552 5687 3532 5688 3553 5689 3532 5690 3554 5691 3532 5692 3555 5693 3532 5694 3556 5695 3532 5696 3557 5697 3532 5698 3558 5699 3532 5700 3559 5701 3532 5702 3560 5703 3532 5704 3561 5705 3532 5706 3562 5707 3532 5708 3563 5709 3532 5710 3564 5711 3532 5712 3565 5713 3532 5714 3566 5715 3532 5716 3567 5717 3532 5718 3568 5719 3532 5720 3569 5721 3532 5722 3570 5723 3532 5724 3531 5726 3577 5727 3578 5728 3579 5729 3578 5730 3580 5731 3578 5732 3581 5733 3578 5734 3583 5737 3584 5738 3583 5739 3585 5740 3583 5741 3586 5742 3583 5743 3587 5744 3583 5746 3590 5747 3583 5748 3592 5749 3583 5750 3594 5753 3595 5754 3594 5755 3596 5756 3594 5758 3599 5759 3594 5760 3602 5763 3603 5764 3602 5765 3604 5766 3602 5767 3605 5768 3602 5769 3606 5770 3602 5771 3607 5772 3602 5774 3610 5775 3602 5776 3612 5777 3602 5778 3614 5781 3615 5782 3614 5783 3616 5784 3614 5786 3619 5787 3614 5788 3621 5789 3614 5790 3622 5791 3614 5792 3623 5793 3614 5794 3624 5795 3614 5796 3625 5797 3614 5798 3627 5801 3628 5802 3627 5803 3629 5804 3627 5806 3632 5807 3627 5808 3634 5809 3627 5810 3636 5813 3637 5814 3636 5815 3638 5816 3636 5818 3641 5819 3636 5820 3643 5821 3636 5822 3644 5823 3636 5824 3577 5826 3651 5827 3652 5828 3653 5829 3652 5830 3654 5831 3652 5832 3655 5833 3652 5834 3656 5835 3652 5836 3657 5837 3652 5838 3658 5839 3652 5840 3659 5841 3652 5842 3660 5843 3652 5844 3661 5845 3652 5846 3662 5847 3652 5848 3663 5849 3652 5850 3651 5852 3669 5853 3670 5854 3671 5856 3673 5857 3674 5860 3677 5861 3678 5862 3679 5864 3681 5865 3682 5866 3683 5867 3684 5870 3687 5871 3684 5873 3693 5874 3694 5875 3695 5878 3698 5879 3699 5881 3700 5882 3701 5883 3702 5884 3701 5886 3708 5887 3709 5888 3710 5891 3713 5894 3714 5895 3715 5897 3717 5898 3718 5901 3721 5902 3722 5903 3723 5904 3724 5906 3726 5907 3727 5910 3730 5911 3731 5912 3730 5914 3738 5915 3739 5916 3740 5919 3743 5920 3740 5922 3749 5923 3750 5924 3749 5926 3756 5927 3757 5928 3758 5930 3759 5931 3758 5933 3764 5934 3765 5937 3766 5940 3769 5941 3770 5944 3773 5945 3774 5948 3777 5949 3774 5951 3782 5952 3783 5953 3782 5955 3796 5956 3797 5957 3798 5958 3799 5959 3800 5960 3801 5961 3802 5962 3803 5963 4237 5964 4238 5965 4239 5966 4240 5967 4241 5968 4242 5970 4244 5971 4245 5973 4246 5974 4247 5975 4248 5976 4249 5977 4250 5978 4251 5979 4252 5980 4246 5982 4255 5984 4256 5985 4257 5986 4258 5987 4259 5988 4260 5989 4261 5990 4255 5993 4264 5995 4265 5996 4266 5997 4267 5998 4268 5999 4269 6000 4270 6001 4264 6004 4245 6005 4264 6007 4275 6008 4276 6012 4277 6014 4278 6015 4279 6016 4280 6017 4281 6018 4282 6019 4283 6020 4284 6021 4277 6024 4287 6026 4288 6027 4289 6028 4290 6029 4291 6030 4292 6031 4293 6032 4294 6033 4287 6037 4276 6038 4287 6040 4299 6041 4300 6042 4302 6043 4303 6044 4304 6045 4305 6046 4306 6047 4307 6048 4308 6049 4309 6050 4300 6051 4299 6053 4317 6054 4318 6055 4320 6059 4321 6061 4322 6062 4323 6063 4324 6064 4325 6065 4326 6066 4327 6067 4321 6070 4330 6072 4331 6073 4332 6074 4333 6075 4334 6076 4335 6077 4336 6078 4330 6081 4339 6083 4340 6084 4341 6085 4342 6086 4343 6087 4344 6088 4345 6089 4346 6090 4339 6093 4349 6097 4350 6098 4351 6099 4352 6100 4353 6101 4354 6104 4349 6105 4357 6109 4358 6111 4359 6112 4360 6114 4362 6116 4363 6123 4357 6124 4368 6128 4369 6129 4370 6130 4371 6131 4372 6132 4373 6135 4368 6138 4320 6141 4378 6142 4379 6146 4383 6147 0", {"items.rivet", 0, "stats.rivet", 815, "levels.rivet", 989, "rivet/note.rivet", 1036, "loot.rivet", 1050, "rivet/prelude.rivet", 1226, "hero.rivet", 1248, "rivet/hits.rivet", 1789, "foes.rivet", 1850, "fight.rivet", 2791, "looks.rivet", 2879, "rivet/language.rivet", 3019, "rivet/text.rivet", 3646, "screen.rivet", 3789, "world.rivet", 4232, "main.rivet", 4380}, debug.info(1, "l") - 17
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

local function rivet_kids_why(x: Instance, kind: any, path: string): string?
	local function a(class: string): string
		local an = string.find(class, "^[AEIO]") ~= nil or string.find(class, "^Un[^i]") ~= nil
		return if an then `an {class}` else `a {class}`
	end

	local class = if type(kind) == "string" then kind else kind[1]

	if not x:IsA(class) then
		return `\`{path}\` is {a(x.ClassName)}, not {a(class)} ({x:GetFullName()})`
	end

	if type(kind) == "string" then
		return nil
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `\`{path}.{kind[i]}\` is missing from {x:GetFullName()}`
		end

		local why = rivet_kids_why(c, kind[i + 1], `{path}.{kind[i]}`)

		if why ~= nil then
			return why
		end
	end

	return nil
end

local function rivet_as_kids_sure(x: Instance?, kids: { any }, what: string, name: string, class: boolean?, ...): Instance
	local found = rivet_as_kids(x, kids, class)

	if found ~= nil then
		return found
	end

	local why = if x == nil then nil else rivet_kids_why(x, kids, name)

	if why == nil then
		error(`\`{what}\` is nil`, 2)
	end

	error(`\`{what}\` is nil: {why}`, 2)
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
local rivet_reply = Instance.new("RemoteEvent")
rivet_reply.Name = "rivet reply"
rivet_reply.Parent = rivet_remotes
local remote_input_Fight_attack = Instance.new("RemoteEvent")
remote_input_Fight_attack.Name = "input Fight.attack"
remote_input_Fight_attack.Parent = rivet_remotes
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
local remote_input_Fight_attack_limit = rivet_limit(12)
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
	{ "attack", "Aim", "presses", remote_input_Fight_attack, remote_input_Fight_attack_limit, 8 },
})

rivet_said[8] = {"Fight.attack.Pressed", false, "a"}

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
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false, fought = workspace:GetServerTimeNow() - 60, used = workspace:GetServerTimeNow() - 60, swung = workspace:GetServerTimeNow() - 60, food = {}, health_pool = 0, mana_pool = 0, placed = false}
end, { "stats", "mana", "fallen", "fought", "used", "swung", "food", "health_pool", "mana_pool", "placed" })

rivet_mirror_kind(Vitals, "Vitals", {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
})

rivet_per_player_start()
local give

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

@native local function Item_info(self: number)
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
		local info: {any} = Item_info(item)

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

local function blow(attack_: number, defense: number, str: number, critical_chance: number, block_chance: number, critical_roll: number, block_roll: number)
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

@native local function exp_to_next_level(level: number)
	return rivet_top.exp_for_level(level + 1)
end

@native function rivet_top.quest_gold(level: number)
	local _31 = 100 + math.floor(level ^ 1.18 * 300)
	if _31 * 0 ~= 0 then rivet_whole("math.floor") end
	return _31
end

function rivet_top.quest_exp(level: number)
	return 10 + exp_to_next_level(level) * 0.6666666666666666 * level ^ (-0.16666666666666666)
end

function rivet_top.monster_exp(level: number)
	local kills_to_level: number = 7 * (1 + level ^ 1.21 - level ^ 1.1)
	return exp_to_next_level(level) / kills_to_level
end

@native function rivet_top.monster_gold(level: number)
	return 10 + 3 * (level - 1)
end

function rivet_top.stat_points(level: number)
	return 3 * (level - 1)
end

local piles: {any} = {}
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
	local info: {any} = Item_info(item)
	local _32 = Instance.new("Part")
	_32.Name = info.name
	_32.Size = Vector3.new(1.2, 1.2, 1.2)
	_32.CFrame = CFrame.new(at)
	_32.Color = rivet_top.rarity_color(info.rarity)
	_32.Material = Enum.Material.Neon
	_32.AssemblyLinearVelocity = fling
	_32.Parent = rivet_top.loot_folder
	local loot = rivet_tag(_32, "Loot", "item", rivet_names_Item[item + 1], "count", count_)
	table.insert(piles, {loot = loot, owners = rivet_set_of(owners), open_at = workspace:GetServerTimeNow() + 60, took = {}})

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

			for _34 = 1, #piles do
				local pile = piles[_34]

				if pile.loot ~= loot then
					_33 += 1
					piles[_33] = pile
				end
			end

			for _34 = #piles, _33 + 1, -1 do
				piles[_34] = nil
			end
		end

		loot:Destroy()
	end, true))
end

function rivet_top.drop_on_ground(item: number, count_: number, at: vector)
	rivet_top.drop_loot(item, count_, at, {}, Vector3.new(0, 10, 0))
	local _35 = #piles
	remote_yours:FireAllClients((piles[_35] or rivet_past_end(piles, _35)).loot)
end

local function pick_up(player, loot)
	local _37 = nil

	for _, pile: {any} in piles do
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
	local info: {any} = Item_info(rivet_Loot_item(loot))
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
	elseif give(player, loot_item, rivet_Loot_count(loot)) then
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

			for _40 = 1, #piles do
				local other = piles[_40]

				if other.loot ~= loot then
					_39 += 1
					piles[_39] = other
				end
			end

			for _40 = #piles, _39 + 1, -1 do
				piles[_40] = nil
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

		rivet_follow(_42, _43, rivet_shows[9])
		_42.Parent = rivet_board
	end
end, true))

@native local function refresh(player)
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

	local vitals_stats_: {any} = rivet_top.stats_of(hero.level, hero.points, hero.gear, food)
	vitals.stats = vitals_stats_
	rivet_dirty(Vitals, vitals)
	vitals.mana = math.min(vitals.mana, vitals_stats_.max_mana)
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

	humanoid.MaxHealth = vitals_stats_.max_health
	humanoid.WalkSpeed = vitals.stats.walk_speed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = vitals.stats.jump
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

	while hero.level < 49 and hero.exp >= exp_to_next_level(hero.level) do
		local hero_level: number = hero.level
		hero.exp -= exp_to_next_level(hero_level)
		rivet_dirty(Hero, hero)
		hero.level = hero_level + 1
		rivet_show(rivet_shows[9])
		rivet_dirty(Hero, hero)
		remote_leveled:FireAllClients(rivet_pack.leveled(player, hero.level))
		refresh(player)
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

@native function give(player, item: number, count_: number)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return false
	end

	local most: number = Item_info(item).stack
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
	refresh(player)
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
	local info: {any} = Item_info(item)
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
		give(player, worn_, 1)
	end

	hero.gear[slot] = item
	rivet_dirty(Hero, hero)
	refresh(player)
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

	if not give(player, worn_, 1) then
		remote_tell:FireClient(player, "Your bag is full")
		return
	end

	hero.gear[slot] = nil
	rivet_dirty(Hero, hero)
	refresh(player)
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
	local effect: {any} = Item_info(item).effect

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
		refresh(player)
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
	local next_: number = exp_to_next_level(hero.level)
	hero.exp = math.clamp(hero.exp - next_ * 0.2, 0, next_)
	rivet_dirty(Hero, hero)
	hero.last_spot = nil
	rivet_dirty(Hero, hero)
	player:LoadCharacterAsync()
end

Players.CharacterAutoLoads = false

Hero.loaded:Connect(rivet_thread("`on` at hero.rivet:362", function(player, _: {any})
	player:LoadCharacterAsync()
end))

function rivet_top.fell(player, at: CFrame)
	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	vitals.fallen = true
	rivet_dirty(Vitals, vitals)

	task.delay(3, rivet_thread("`after` at hero.rivet:370", function()
		local stone = Instance.new("Part")
		stone.Name = "Tombstone"
		stone.Size = Vector3.new(2, 3, 0.6)
		stone.CFrame = at
		stone.Color = Color3.fromRGB(120, 120, 125)
		stone.Material = Enum.Material.Slate
		stone.Anchored = true
		stone.CanCollide = false
		stone.Parent = workspace

		task.delay(300, rivet_thread("`after` at hero.rivet:382", function()
			stone:Destroy()
		end, true))
	end, true))

	task.delay(70, rivet_thread("`after` at hero.rivet:387", function()
		if vitals.fallen then
			rivet_top.send_home(player)
		end
	end))
end

rivet_live.spawned():Connect(rivet_thread("`on` at hero.rivet:394", function(player, character, life)
	local hero: {any} = Hero.saves[player]

	if hero == nil then
		return
	end

	local vitals: {any} = Vitals.of[player]

	if vitals == nil then
		return
	end

	refresh(player)
	local character_Humanoid = rivet_child_sure(character, "Humanoid")
	character_Humanoid.Health = character_Humanoid.MaxHealth
	vitals.mana = vitals.stats.max_mana
	rivet_dirty(Vitals, vitals)

	if not vitals.placed then
		vitals.placed = true
		local spot: vector? = hero.last_spot

		if spot ~= nil then
			character:PivotTo(CFrame.new(spot + Vector3.new(0, 3, 0)))
		end
	end

	local _48 = rivet_thread("`every` at hero.rivet:409", function()
		hero.last_spot = rivet_child_sure(character, "HumanoidRootPart").Position
		rivet_dirty(Hero, hero)
	end, true)

	rivet_top.every(5, _48, life)

	life:Connect(rivet_thread("`on` at hero.rivet:413", function()
		if rivet_child_sure(character, "Humanoid").Health > 0 then
			return
		end

		rivet_top.fell(player, rivet_child_sure(character, "HumanoidRootPart").CFrame)
	end, true))
end, true))

local _49 = rivet_thread("`every` at hero.rivet:424", @native function()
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
			refresh(player)
		end

		local fighting: boolean = now - vitals.fought <= 4
		local health_times: number = if fighting then 0 else 1
		local mana_times: number = if fighting then 0.5 else 1
		local vitals_stats: {any} = vitals.stats
		local vitals_health_pool: number = vitals.health_pool + vitals_stats.health_regen * health_times * 0.5
		vitals.health_pool = vitals_health_pool
		local vitals_mana_pool: number = vitals.mana_pool + vitals_stats.mana_regen * mana_times * 0.5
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

local brains: {any} = {}
rivet_top.foe_folder = Instance.new("Folder")
rivet_top.foe_folder.Name = "Foes"
rivet_top.foe_folder.Parent = workspace
local dice: Random = Random.new()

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

local function stop(brain: {any})
	brain.push.VectorVelocity = Vector3.new(0, 0, 0)
end

function rivet_top.move(brain: {any}, toward: vector, speed: number)
	local from: vector = brain.body.Position
	local way: vector = rivet_top.flat(toward - from)

	if vector.magnitude(way) < 0.01 then
		stop(brain)
		return
	end

	brain.push.VectorVelocity = vector.normalize(way) * speed
	brain.turn.CFrame = CFrame.lookAt(from, from + way)
end

local function become(brain: {any}, mood: number)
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

	local turn: number = brain.next_turn or dice:NextInteger(1, 360)
	brain.next_turn = nil
	local rad: number = math.rad(turn)
	local brain_body_____ = brain.body
	local from: vector = rivet_top.flat(brain_body_____.Position)
	local goal: vector = from + Vector3.new(math.cos(rad), 0, math.sin(rad)) * dice:NextInteger(10, 50)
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
		become(brain, 1)
		return
	end

	if not rivet_top.sight(brain, nil, false, nil) then
		brain.target = nil
		stop(brain)
		become(brain, 1)
		return
	end

	rivet_top.move(brain, target.Position + target.AssemblyLinearVelocity * 0.1, brain.speed)

	if rivet_top.gap(brain, target) <= brain.range then
		become(brain, 4)
	end
end

function rivet_top.ready(brain: {any}, target)
	if rivet_top.health_of(target) <= 0 then
		brain.target = nil
		become(brain, 1)
		return
	end

	if rivet_top.gap(brain, target) > brain.range then
		become(brain, 3)
	elseif os.clock() - brain.last_attack >= brain.attack_speed then
		brain.last_attack = os.clock()
		become(brain, 5)
	else
		stop(brain)
	end
end

function rivet_top.attack(brain: {any}, target)
	local from: vector = brain.body.Position
	brain.turn.CFrame = CFrame.lookAt(from, Vector3.new(target.Position.X, from.Y, target.Position.Z))

	if vector.magnitude(target.AssemblyLinearVelocity) > 3 then
		rivet_top.move(brain, target.Position, brain.speed * 0.7)
	else
		stop(brain)
	end

	rivet_top.strike(brain, target)
	become(brain, 6)
end

function rivet_top.think(brain: {any})
	local body = brain.body
	local _59 = rivet_Foe_mood(body)

	if _59 == 0 then
		if brain.nearest ~= nil then
			become(brain, 1)
		end
	elseif _59 == 1 then
		stop(brain)

		if brain.target ~= nil then
			become(brain, 3)
			return
		end

		local nearest = brain.nearest

		if nearest ~= nil then
			local brain_aggression: number = brain.aggression

			if vector.magnitude(nearest.Position - body.Position) <= brain_aggression and rivet_top.sight(brain, brain_aggression, true, nil) then
				brain.next_turn = nil
				brain.target = brain.nearest
				become(brain, 3)
			elseif rivet_top.roam(brain) then
				become(brain, 2)
			end
		elseif os.clock() - brain.since >= 3 then
			become(brain, 0)
		end
	elseif _59 == 2 then
		if brain.target ~= nil then
			become(brain, 3)
			return
		end

		local nearest = brain.nearest

		if nearest ~= nil then
			local brain_aggression_: number = brain.aggression

			if vector.magnitude(nearest.Position - body.Position) <= brain_aggression_ and rivet_top.sight(brain, brain_aggression_, true, nil) then
				brain.target = brain.nearest
				become(brain, 3)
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
				if dice:NextNumber() > 0.5 then
					brain.next_turn = turn + dice:NextInteger(-35, 35)
				end
			end

			stop(brain)
			become(brain, 1)
			return
		end

		local ahead: vector = body.Position + brain.push.VectorVelocity / 4
		local ground_here: {any}? = rivet_top.ray(body.Position, body.Position - Vector3.new(0, 50, 0), rivet_top.see_through())
		local ground_ahead: {any}? = rivet_top.ray(ahead, ahead - Vector3.new(0, 50, 0), rivet_top.see_through())
		local drop: number = ((if ground_here ~= nil then ground_here.at.Y else nil) or 0) - ((if ground_ahead ~= nil then ground_ahead.at.Y else nil) or -50)
		local stuck: boolean = os.clock() - brain.last_roam >= 1 and vector.magnitude(body.AssemblyLinearVelocity) <= brain.speed / 10

		if drop >= math.max(body.Size.Y, 6) or stuck then
			stop(brain)
			become(brain, 1)
		end
	elseif _59 == 3 then
		local target = brain.target

		if target ~= nil then
			rivet_top.follow(brain, target)
		else
			become(brain, 1)
		end
	elseif _59 == 4 then
		local target = brain.target

		if target ~= nil then
			rivet_top.ready(brain, target)
		else
			become(brain, 1)
		end
	elseif _59 == 5 then
		local target = brain.target

		if target ~= nil then
			rivet_top.attack(brain, target)
		else
			become(brain, 1)
		end
	elseif _59 == 6 then
		if os.clock() - brain.since >= 0.2 then
			become(brain, 4)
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

			local hit: {any} = blow(brain.damage, stats.defense, 0, 0, stats.block_chance, 1, dice:NextNumber())
			rivet_top.hurt(player, hit.damage)
			remote_struck:FireAllClients(target.Position, hit.damage, false, hit.blocked)
		else
			local _60 = nil

			for _, other: {any} in brains do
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

function rivet_top.hurt_foe(brain: {any}, damage: number, by, critical: boolean)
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

					if target ~= root and (mine < theirs or dice:NextNumber() <= 0.3) then
						brain.target = root
					end
				elseif rivet_Foe_mood(body) ~= 7 then
					if rivet_top.sight(brain, nil, false, root) then
						become(brain, 3)
					elseif rivet_Foe_mood(body) == 0 then
						become(brain, 1)
					end
				end
			end

			local brain_dealt: {any} = brain.dealt
			brain_dealt[player] = (brain_dealt[player] or 0) + counted
		end
	end

	if rivet_Foe_health(body) <= 0 then
		rivet_top.reward(brain)
		stop(brain)
		become(brain, 7)
		body.Anchored = true
		body.CanCollide = false

		task.delay(5, rivet_thread("`after` at foes.rivet:559", function()
			body:Destroy()
		end, true))
	end
end

function rivet_top.brain_of(foe)
	local _61 = nil

	for _, brain: {any} in brains do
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
				local _66 = dice:NextNumber()
				local _67 = math.floor(lots)
				if _67 * 0 ~= 0 then rivet_whole("math.floor") end
				_64 = _66 >= lots - _67
			end

			if _64 then
				continue
			end

			local chance: number = drop.chance

			while chance > dice:NextNumber() do
				chance -= 1
				local drop_item_: number = drop.item
				local drop_info: {any} = Item_info(drop_item_)
				local unique: boolean = drop_info.rarity ~= 0 or drop_info.slot ~= nil
				local given: {any}

				if unique then
					local _68 = dice:NextInteger(1, #owners)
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

				local fling: vector = Vector3.new((dice:NextNumber() - 0.5) * 24, (2 + dice:NextNumber()) * 30, (dice:NextNumber() - 0.5) * 24) * (1 + (lots - 1) / 27)
				rivet_top.drop_loot(drop_item_, count_, at, given, fling)
			end
		end
	end
end

@native function rivet_top.spawn_spot(region_)
	for _ = 1, 5 do
		local x: number = 0.9 * dice:NextInteger(-region_.Size.X // 2, region_.Size.X // 2)
		local z: number = 0.9 * dice:NextInteger(-region_.Size.Z // 2, region_.Size.Z // 2)
		local top: vector = (region_.CFrame * CFrame.new(x, region_.Size.Y / 2, z)).Position
		local hit: {any}? = rivet_top.ray(top, top - Vector3.new(0, region_.Size.Y, 0), rivet_top.see_through())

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

	if info_scales and rivet_top.night() and dice:NextInteger(1, 750) == 13 then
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
		scale = 1 + dice:NextInteger(-5, 5) / 100
		range *= scale
	end

	local size: number = info.size * scale
	local health: number = info.health * health_times
	local part = Instance.new("Part")
	part.Name = info.name
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(size, size, size)
	part.CFrame = CFrame.new(at + Vector3.new(0, size, 0)) * CFrame.Angles(0, math.rad(math.random(1, 360)), 0)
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
	turn.CFrame = part.CFrame
	part:SetNetworkOwner()
	local body = rivet_tag(part, "Foe", "kind", rivet_names_Kind[rivet_Spawns_kind(region_) + 1], "level", level, "health", health, "max_health", health, "giant", giant)
	local brain: {any} = {body = body, region = region_, push = push, turn = turn, speed = speed, damage = info.damage * damage_times, defense = info.defense, range = range, aggression = aggression, attack_speed = attack_speed, detection = detection, vision = vision, exp_times = exp_times, gold_times = gold_times, loot_times = loot_times, boosted = boosted, since = os.clock(), target = nil, nearest = nil, nearby = {}, attacker = nil, last_attack = -math.huge, last_roam = -math.huge, roam_from = Vector3.new(0, 0, 0), roam_to = Vector3.new(0, 0, 0), roam_turn = nil, next_turn = nil, dealt = {}, rewarded = false}
	table.insert(brains, brain)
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

	for _, other: {any} in brains do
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

local _70 = rivet_thread("`every` at foes.rivet:823", @native function()
	for _, brain: {any} in brains do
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

		for _74 = 1, #brains do
			local _75 = brains[_74]

			if _72(_75) then
				_73 += 1
				brains[_73] = _75
			end
		end

		for _74 = #brains, _73 + 1, -1 do
			brains[_74] = nil
		end
	end
end, true)

rivet_top.every(0.2, _70, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
rivet_top.spawn_turns = 0

local _76 = rivet_thread("`every` at foes.rivet:837", @native function()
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

		for _, brain: {any} in brains do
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
	local gear: number? = if weapon ~= nil then Item_info(weapon).gear else nil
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
		local shot: {any} = rivet_top.ray(root.Position, root.Position + way * 120, {rivet_as_kids_sure(player.Character, rivet_kids_Character, "player.Character", "Character", false)})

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

		local blow_hit: {any} = blow(stats.damage, brain.defense, stats.str, stats.critical_chance, 0, rivet_top.dice_:NextNumber(), 1)
		rivet_top.hurt_foe(brain, blow_hit.damage, player, blow_hit.critical)
	end
end, true, nil, 8))

rivet_top.WHITE = Color3.fromRGB(245, 240, 230)
rivet_top.INK = Color3.fromRGB(30, 24, 20)
rivet_top.BAR_BACK = Color3.fromRGB(40, 20, 20)
rivet_top.BAR = Color3.fromRGB(220, 60, 50)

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
	local _85 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _85[1], _85[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

@native function rivet_top.short(n: number, language: number)
	if n ~= n or math.abs(n) == math.huge then
		return `{n}`
	end

	local _86 = math.floor(math.abs(n))
	if _86 * 0 ~= 0 then rivet_whole("math.floor") end
	local digits: string = string.format("%.0f", _86)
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
	local _87 = rivet_tuple(2, rivet_top.ordinal_parts(rivet_top.ordinal_plural_of(n, language), language)) or {"", ""}
	local before: string, after: string = _87[1], _87[2]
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
local LIGHT: Color3 = Color3.fromRGB(240, 236, 228)
rivet_top.DIM = Color3.fromRGB(160, 152, 140)
rivet_top.HEALTH = Color3.fromRGB(214, 52, 48)
rivet_top.MANA = Color3.fromRGB(60, 120, 230)
rivet_top.EXP = Color3.fromRGB(240, 200, 60)
rivet_top.GOLD = Color3.fromRGB(255, 210, 60)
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
		local _88 = Instance.new("Part")
		_88.Name = "Roof"
		_88.Size = Vector3.new(18, 4, 16)
		_88.CFrame = walls.CFrame * CFrame.new(0, 7, 0)
		_88.Color = rivet_top.ROOF
		_88.Material = Enum.Material.Slate
		_88.Anchored = true
		_88.Parent = model___
	end

	do
		local _89 = Instance.new("Part")
		_89.Name = "Door"
		_89.Size = Vector3.new(4, 7, 0.4)
		_89.CFrame = walls.CFrame * CFrame.new(0, -1.5, -7.1)
		_89.Color = Color3.fromRGB(80, 54, 36)
		_89.Material = Enum.Material.Wood
		_89.Anchored = true
		_89.Parent = model___
	end

	return model___
end

function rivet_top.mushroom(at: vector, tall: number)
	local model____ = Instance.new("Model")
	model____.Name = "Mushroom"

	do
		do
			local _90 = Instance.new("Part")
			_90.Name = "Stem"
			_90.Shape = Enum.PartType.Cylinder
			_90.Size = Vector3.new(tall, tall / 5, tall / 5)
			_90.CFrame = CFrame.new(at + Vector3.new(0, tall / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
			_90.Color = rivet_top.STEM
			_90.Material = Enum.Material.SmoothPlastic
			_90.Anchored = true
			_90.Parent = model____
		end

		do
			local _91 = Instance.new("Part")
			_91.Name = "Cap"
			_91.Shape = Enum.PartType.Ball
			_91.Size = Vector3.new(tall, tall / 2, tall)
			_91.CFrame = CFrame.new(at + Vector3.new(0, tall, 0))
			_91.Color = rivet_top.CAP
			_91.Material = Enum.Material.SmoothPlastic
			_91.Anchored = true
			_91.Parent = model____
		end
	end

	return model____
end

function rivet_top.region(name: string, at: vector, size: vector, kind: number, count_: number)
	local _92 = Instance.new("Part")
	_92.Name = name
	_92.Size = size
	_92.CFrame = CFrame.new(at)
	_92.Transparency = 1
	_92.Anchored = true
	_92.CanCollide = false
	_92.CanQuery = false
	_92.CanTouch = false
	return rivet_tag(_92, "Spawns", "kind", rivet_names_Kind[kind + 1], "count", count_)
end

function rivet_top.build_world()
	Lighting.ClockTime = 10
	local folder = Instance.new("Folder")
	folder.Name = "World"

	do
		do
			local _93 = Instance.new("Part")
			_93.Name = "Ground"
			_93.Size = Vector3.new(600, 4, 600)
			_93.CFrame = CFrame.new(0, -2, -150)
			_93.Color = rivet_top.GROUND
			_93.Material = Enum.Material.Grass
			_93.Anchored = true
			_93.Parent = folder
		end

		do
			local _94 = Instance.new("Part")
			_94.Name = "Road"
			_94.Size = Vector3.new(14, 0.2, 300)
			_94.CFrame = CFrame.new(0, 0.1, -120)
			_94.Color = rivet_top.PATH
			_94.Material = Enum.Material.Ground
			_94.Anchored = true
			_94.Parent = folder
		end

		do
			local _95 = Instance.new("SpawnLocation")
			_95.Name = "Mushtown"
			_95.Size = Vector3.new(12, 1, 12)
			_95.CFrame = CFrame.new(rivet_top.TOWN_SPAWN - Vector3.new(0, 3.5, 0))
			_95.Color = rivet_top.PATH
			_95.Material = Enum.Material.Cobblestone
			_95.Anchored = true
			_95.Duration = 0
			_95.Parent = folder
		end

		local model_____ = Instance.new("Model")
		model_____.Name = "Mushtown"

		do
			rivet_top.house(Vector3.new(-30, 0, 10), 90).Parent = model_____
			rivet_top.house(Vector3.new(30, 0, 10), -90).Parent = model_____
			rivet_top.house(Vector3.new(-30, 0, 40), 90).Parent = model_____
			rivet_top.house(Vector3.new(30, 0, 40), -90).Parent = model_____
			rivet_top.house(Vector3.new(0, 0, 60), 180).Parent = model_____
		end

		model_____.Parent = folder
		local model______ = Instance.new("Model")
		model______.Name = "Forest"

		do
			do
				for i = 1, 40 do
					local x: number = i * 37 % 260 - 130
					local z: number = -60 - i * 53 % 220

					do
						if -12 > x or x > 12 then
							rivet_top.mushroom(Vector3.new(x, 0, z), 10 + i * 7 % 14).Parent = model______
						end
					end
				end
			end
		end

		model______.Parent = folder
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

local _96 = rivet_thread("`every` at world.rivet:146", function()
	Lighting.ClockTime = (Lighting.ClockTime + 0.02) % 24
end, true)

rivet_top.every(1, _96, setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives))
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
			info = Item_info,
		},
	},
	["stats"] = {
		stats_of = rivet_top.stats_of,
		blow = blow,
	},
	["levels"] = {
		exp_for_level = rivet_top.exp_for_level,
		exp_to_next_level = exp_to_next_level,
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
		refresh = refresh,
		alive = rivet_top.alive,
		hurt = rivet_top.hurt,
		gain_exp = rivet_top.gain_exp,
		give = give,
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
	["world"] = {
		build_world = rivet_top.build_world,
	},
}
