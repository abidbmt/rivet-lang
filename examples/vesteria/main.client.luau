--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local rivet_top = {}
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 2569 1373 2582 1404 2592 2277 2600 4477 2606 5099 2616 6397 2632 58 2633 73 2636 74 2637 73 2638 75 2639 73 2640 58 2643 81 2646 82 2647 81 2648 83 2649 81 2650 58 2652 262 2653 316 2654 317 2655 316 2656 327 2657 316 2658 336 2659 316 2660 346 2661 316 2662 355 2663 316 2664 366 2665 316 2666 374 2667 316 2668 382 2669 316 2670 391 2671 316 2672 398 2673 316 2674 411 2675 316 2676 419 2677 316 2678 432 2679 316 2680 445 2681 316 2682 454 2683 316 2684 466 2685 316 2686 475 2687 316 2688 485 2689 316 2690 494 2691 316 2692 508 2693 316 2694 516 2695 316 2696 525 2697 316 2698 534 2699 316 2700 545 2701 316 2702 554 2703 316 2704 564 2705 316 2706 572 2707 316 2708 584 2709 316 2710 591 2711 316 2712 600 2713 316 2714 608 2715 316 2716 621 2717 316 2718 634 2719 316 2720 646 2721 316 2722 654 2723 316 2724 663 2725 316 2726 672 2727 316 2728 681 2729 316 2730 694 2731 316 2732 705 2733 316 2734 716 2735 316 2736 728 2737 316 2738 741 2739 316 2740 754 2741 316 2742 762 2743 316 2744 774 2745 316 2746 786 2747 316 2748 799 2749 316 2750 810 2751 316 2752 822 2753 316 2754 833 2755 316 2756 262 2758 1040 2759 1041 2760 1040 2762 1044 2763 1045 2764 1044 2766 1065 2767 1066 2768 1065 2770 1085 2771 1086 2773 1088 2774 1089 2776 1090 2777 1091 2779 1093 2780 1094 2781 1095 2787 1088 2788 1122 2790 1228 2791 1229 2792 1230 2795 1233 2796 1234 2797 1236 2798 1237 2800 1238 2811 1239 2812 1240 2813 1241 2814 1242 2815 1245 2816 1246 2817 1247 2818 1248 2820 1250 2821 1251 2830 1245 2832 1254 2833 1255 2834 1256 2839 1228 2841 1321 2842 1330 2843 1321 2846 1334 2850 1373 2851 1386 2853 1388 2854 1389 2857 1392 2858 1389 2860 1524 2861 1525 2863 1527 2864 1528 2865 1529 2869 1533 2870 1529 2872 1787 2873 1788 2874 1789 2887 1791 2888 1792 2889 1793 2890 1794 2891 1795 2893 1797 2894 1798 2896 1799 2897 1800 2898 1801 2899 1802 2900 1803 2901 1804 2902 1805 2903 1798 2907 1791 2909 1809 2910 1810 2914 1787 2918 1815 2919 1816 2922 1815 2924 1819 2925 1820 2931 1821 2941 1822 2944 2162 2945 2163 2955 2164 2956 2165 2958 2167 2959 2168 2960 2169 2963 2172 2964 2173 2968 2162 2970 2212 2971 2213 2983 2212 2985 2584 2986 2592 2987 2593 2988 2592 2989 2612 2990 2592 2991 2633 2992 2592 2993 2658 2994 2592 2995 2675 2996 2592 2997 2584 2999 3432 3000 3433 3001 3434 3002 3435 3003 3436 3004 3437 3005 3438 3006 3439 3008 3441 3009 3442 3014 3443 3016 3444 3017 3445 3018 3446 3031 3447 3032 3448 3033 3449 3034 3450 3035 3443 3039 3442 3042 3433 3044 3455 3045 3456 3049 3432 3050 3840 3052 3843 3053 3844 3059 3846 3060 3847 3061 3848 3062 3849 3063 3850 3064 3851 3065 3852 3066 3853 3067 3854 3068 3855 3069 3856 3070 3846 3073 3843 3075 3860 3076 3861 3082 3862 3085 3860 3087 3865 3088 3866 3094 3867 3095 3868 3097 3870 3098 3871 3102 3865 3103 4019 3104 4020 3105 4021 3106 4022 3108 4024 3109 4025 3110 4026 3111 4027 3112 4028 3113 4029 3114 4030 3115 4031 3116 4032 3117 4033 3118 4034 3119 4035 3120 4025 3121 4024 3123 4040 3124 4041 3125 4043 3129 4044 3130 4045 3131 4046 3132 4047 3134 4049 3136 4050 3141 4043 3142 4050 3144 4055 3145 4056 3146 4058 3150 4059 3151 4060 3152 4061 3153 4062 3156 4058 3157 4062 3159 4066 3160 4067 3161 4069 3165 4070 3166 4071 3167 4072 3170 4069 3171 4072 3173 4076 3174 4077 3175 4079 3178 4080 3179 4079 3180 4081 3181 4079 3182 4082 3183 4079 3184 4083 3185 4079 3186 4084 3187 4079 3188 4077 3190 4089 3191 4090 3192 4091 3193 4092 3194 4093 3195 4094 3197 4096 3198 4097 3208 4098 3209 4099 3212 4102 3213 4104 3214 4105 3215 4106 3216 4107 3217 4108 3219 4110 3220 4111 3222 4112 3223 4113 3225 4114 3234 4115 3235 4116 3236 4117 3237 4118 3238 4111 3241 4121 3242 4122 3243 4123 3244 4124 3245 4125 3247 4126 3254 4127 3255 4128 3258 4129 3263 4130 3264 4131 3265 4128 3269 4121 3272 4104 3273 4136 3275 4138 3276 4139 3277 4140 3279 4141 3280 4142 3281 4143 3282 4144 3284 4146 3285 4147 3286 4148 3289 4150 3290 4151 3297 4215 3299 4216 3305 4218 3306 4219 3307 4220 3310 4223 3311 4224 3312 4225 3321 4284 3322 4285 3323 4284 3325 4308 3326 4309 3327 4308 3329 4423 3330 4428 3331 4429 3332 4428 3333 4437 3334 4428 3335 4423 3337 4483 3338 4484 3339 4483 3341 4577 3342 4578 3345 4579 3346 4578 3347 4580 3348 4578 3350 4583 3351 4584 3352 4585 3353 4586 3354 4587 3355 4588 3356 4589 3357 4590 3358 4591 3359 4592 3360 4593 3361 4596 3363 4598 3364 4599 3365 4600 3366 4601 3367 4602 3370 4605 3371 4606 3375 4577 3379 4638 3380 4639 3381 4640 3382 4639 3383 4641 3384 4639 3385 4638 3387 4708 3388 4709 3390 4779 3391 4780 3404 4782 3405 4783 3406 4784 3407 4785 3408 4786 3409 4787 3410 4788 3411 4789 3412 4790 3413 4791 3414 4794 3416 4796 3417 4797 3418 4798 3419 4799 3420 4800 3423 4803 3424 4804 3425 4805 3426 4806 3427 4807 3428 4808 3429 4809 3430 4810 3431 4811 3432 4812 3433 4813 3434 4816 3436 4818 3438 4819 3439 4820 3440 4821 3441 4822 3442 4818 3444 4825 3448 4829 3449 4830 3453 4779 3455 5504 3456 5505 3458 5507 3459 5508 3462 5511 3463 5512 3466 5515 3467 5516 3470 5519 3471 5520 3474 5523 3475 5524 3478 5527 3479 5528 3482 5531 3483 5532 3486 5535 3488 5537 3489 5538 3490 5537 3491 5539 3492 5537 3493 5540 3494 5537 3495 5541 3496 5537 3497 5542 3498 5537 3499 5543 3500 5537 3501 5544 3502 5537 3503 5545 3504 5537 3505 5546 3506 5537 3507 5547 3508 5537 3509 5548 3510 5537 3511 5549 3512 5537 3513 5550 3514 5537 3515 5551 3516 5537 3517 5552 3518 5537 3519 5553 3520 5537 3521 5554 3522 5537 3523 5555 3524 5537 3525 5556 3526 5537 3527 5557 3528 5537 3529 5558 3530 5537 3531 5559 3532 5537 3533 5560 3534 5537 3535 5561 3536 5537 3537 5562 3538 5537 3539 5563 3540 5537 3541 5564 3542 5537 3543 5565 3544 5537 3545 5566 3546 5537 3547 5567 3548 5537 3549 5568 3550 5537 3551 5569 3552 5537 3553 5570 3554 5537 3555 5571 3556 5537 3557 5572 3558 5537 3559 5573 3560 5537 3561 5574 3562 5537 3563 5575 3564 5537 3565 5576 3566 5537 3567 5577 3568 5537 3569 5578 3570 5537 3571 5579 3572 5537 3573 5580 3574 5537 3575 5581 3576 5537 3577 5582 3578 5537 3579 5583 3580 5537 3581 5535 3583 5867 3584 5868 3585 5869 3586 5868 3587 5870 3588 5868 3589 5867 3591 5875 3592 5876 3593 5877 3594 5876 3595 5878 3596 5876 3597 5879 3598 5876 3599 5880 3600 5876 3601 5875 3603 5886 3604 5887 3605 5888 3606 5887 3607 5889 3608 5887 3609 5890 3610 5887 3611 5886 3613 6086 3614 6087 3615 6088 3617 6090 3618 6091 3621 6094 3622 6095 3623 6096 3625 6098 3626 6099 3627 6100 3628 6101 3631 6104 3632 6101 3634 6110 3635 6111 3636 6112 3639 6115 3640 6116 3642 6117 3643 6118 3644 6119 3645 6118 3647 6199 3648 6200 3649 6199 3651 6204 3652 6205 3653 6204 3655 6221 3656 6222 3657 6223 3658 6224 3659 6225 3660 6226 3661 6227 3662 6228 3663 6229 3664 6230 3665 6231 3666 6244 3667 6245 3668 6246 3669 6247 3670 6248 3671 6249 3672 6250 3673 6251 3674 6252 3675 6253 3676 6254 3678 6256 3679 6257 3680 6258 3681 6259 3682 6260 3683 6261 3685 6262 3686 6263 3692 6265 3693 6266 3694 6267 3695 6268 3697 6269 3698 6270 3705 6265 3707 6273 3709 6274 3710 6275 3711 6276 3712 6277 3713 6278 3714 6279 3715 6280 3716 6273 3720 6257 3721 6273 3723 6285 3724 6286 3725 6287 3726 6288 3727 6290 3728 6291 3729 6292 3730 6293 3731 6294 3733 6295 3734 6296 3736 6297 3737 6298 3739 6299 3744 6300 3745 6301 3746 6302 3747 6303 3748 6304 3749 6296 3752 6307 3754 6308 3755 6309 3756 6310 3758 6311 3763 6312 3764 6313 3765 6314 3766 6315 3767 6316 3768 6307 3771 6319 3778 6320 3785 6321 3795 6290 3796 6321 3798 6325 3799 6326 3803 6330 3804 6331 3806 6333 3807 6334 3808 6333 3809 6335 3810 6333 3811 6336 3812 6333 3813 6337 3814 6333 3815 6338 3816 6333 3817 6331 3819 6342 3820 6343 3821 6345 3822 6346 3824 6347 3833 6348 3835 6349 3836 6350 3842 6352 3844 6353 3845 6354 3846 6355 3847 6356 3849 6357 3854 6358 3855 6359 3856 6360 3857 6361 3858 6362 3859 6352 3862 6365 3864 6366 3865 6367 3866 6368 3868 6369 3873 6370 3874 6371 3875 6372 3876 6373 3877 6374 3878 6365 3882 6378 3883 6379 3884 6380 3885 6381 3888 6384 3892 6387 3893 6384 3895 6390 3896 6391 3897 6392 3898 6394 3899 6395 3900 6396 3901 6397 3902 6398 3903 6399 3904 6400 3905 6401 3907 6404 3908 6405 3909 6406 3911 6408 3917 6412 3918 6408 3920 6417 3921 6418 3927 6419 3930 6421 3931 6422 3934 6425 3941 6427 3942 6428 3943 6429 3946 6432 3947 6433 3948 6434 3952 6437 3953 6438 3954 6439 3955 6440 3956 6441 3957 6442 3958 6443 3960 6444 3966 6446 3972 6448 3973 6449 3974 6450 3975 6451 3977 6452 3982 6453 3983 6454 3984 6455 3985 6456 3986 6457 3987 6458 3989 6459 3990 6460 3997 6448 3998 6463 4000 6464 4003 6466 4004 6467 4005 6468 4006 6469 4008 6470 4009 6472 4012 6473 4014 6475 4018 6479 4019 6480 4021 6481 4024 6438 4025 6481 4027 6486 4028 6487 4034 6489 4035 6490 4038 6493 4040 6490 4042 6496 4043 6497 4044 6498 4047 6501 4053 6502 4054 6504 4058 6507 4059 6508 4065 6510 4066 6511 4067 6510 4068 6512 4076 6513 4077 6512 4078 6515 4079 6512 4080 6517 4081 6512 4082 6518 4089 6519 4090 6518 4091 6521 4092 6518 4093 6512 4095 6508 4097 6525 4098 6526 4104 6528 4105 6526 4107 6537 4108 6538 4109 6539 4110 6540 4111 6541 4112 6542 4113 6543 4115 6544 4121 6546 4127 6547 4135 6549 4137 6550 4138 6551 4140 6552 4145 6553 4146 6554 4147 6555 4148 6549 4151 6558 4157 6559 4163 6561 4165 6562 4170 6558 4171 6566 4172 6567 4173 6568 4174 6569 4175 6570 4176 6571 4178 6572 4179 6573 4186 6575 4188 6576 4195 6566 4197 6580 4199 6581 4200 6582 4201 6583 4203 6584 4208 6585 4209 6586 4210 6587 4211 6580 4214 6590 4215 6591 4216 6592 4217 6593 4219 6594 4224 6595 4225 6596 4226 6597 4228 6598 4233 6590 4234 6601 4235 6602 4236 6603 4237 6604 4239 6605 4244 6606 4245 6607 4246 6608 4248 6609 4253 6601 4255 6612 4256 6613 4262 6614 4275 6616 4276 6617 4277 6618 4280 6619 4283 6620 4284 6621 4285 6622 4286 6623 4289 6624 4296 6625 4297 6626 4300 6628 4302 6623 4303 6619 4306 6632 4307 6633 4313 6634 4319 6635 4322 6637 4323 6638 4325 6640 4327 6642 4331 6538 4332 6642 4334 6648 4335 6649 4339 6650 4341 6651 4342 6652 4344 6653 4349 6654 4350 6655 4351 6656 4352 6657 4353 6650 4356 6660 4357 6661 4358 6662 4359 6663 4360 6664 4361 6665 4362 6666 4363 6667 4365 6668 4370 6660 4372 6671 4373 6672 4378 6649 4379 6672 4381 6677 4382 6678 4383 6679 4384 6680 4385 6681 4386 6682 4387 6683 4388 6684 4389 6685 4390 6678 4391 6677 4393 6689 4394 6690 4395 6692 4396 6693 4397 6694 4398 6695 4399 6696 4400 6697 4402 6698 4408 6699 4409 6700 4415 6701 4423 6702 4429 6704 4431 6705 4432 6706 4434 6707 4439 6708 4440 6709 4441 6710 4442 6704 4445 6713 4446 6714 4447 6715 4448 6716 4449 6717 4450 6718 4451 6719 4452 6720 4453 6721 4456 6722 4459 6723 4464 6692 4465 6723 4467 6728 4468 6729 4469 6730 4470 6732 4471 6733 4472 6734 4473 6735 4474 6736 4476 6737 4485 6738 4487 6739 4493 6740 4494 6741 4496 6742 4497 6743 4499 6744 4504 6745 4505 6746 4506 6741 4510 6732 4511 6741 4513 6751 4514 6752 4515 6753 4516 6754 4517 6756 4518 6757 4519 6758 4520 6759 4522 6760 4523 6761 4529 6763 4531 6764 4532 6765 4533 6766 4534 6767 4535 6763 4538 6770 4540 6771 4541 6772 4542 6773 4543 6774 4544 6770 4547 6777 4549 6778 4550 6779 4551 6780 4552 6781 4553 6782 4554 6783 4555 6784 4556 6785 4557 6786 4558 6777 4562 6756 4563 6777 4565 6791 4566 6792 4567 6793 4568 6794 4569 6795 4570 6796 4572 6797 4573 6798 4580 6799 4581 6800 4584 6792 4585 6800 4587 6804 4588 6805 4589 6806 4590 6808 4595 6809 4601 6810 4609 6812 4611 6813 4612 6814 4613 6815 4614 6816 4615 6817 4616 6818 4617 6819 4618 6820 4619 6812 4622 6823 4624 6824 4625 6825 4626 6826 4627 6827 4629 6828 4638 6829 4639 6830 4640 6831 4641 6823 4644 6834 4645 6835 4646 6836 4647 6837 4648 6838 4649 6839 4650 6840 4651 6841 4652 6842 4654 6843 4655 6844 4662 6834 4664 6847 4665 6848 4668 6808 4669 6848 4671 6853 4672 6854 4673 6855 4674 6856 4675 6857 4676 6858 4677 6859 4679 6860 4685 6862 4691 6863 4699 6865 4701 6866 4702 6867 4703 6868 4704 6869 4705 6870 4706 6871 4707 6872 4708 6865 4711 6875 4712 6876 4713 6877 4714 6878 4715 6879 4716 6880 4717 6881 4718 6882 4719 6883 4720 6875 4722 6886 4723 6887 4727 6890 4728 6891 4729 6892 4730 6893 4731 6894 4732 6895 4734 6896 4735 6897 4741 6899 4743 6900 4748 6890 4749 6854 4750 6890 4752 6906 4753 6907 4754 6908 4755 6909 4756 6910 4757 6911 4758 6912 4759 6913 4760 6914 4762 6915 4763 6916 4770 6907 4771 6916 4773 6921 4774 6922 4775 6923 4776 6924 4777 6925 4778 6926 4779 6927 4780 6928 4782 6930 4788 6932 4790 6933 4791 6934 4792 6935 4793 6936 4794 6937 4795 6938 4796 6939 4797 6932 4800 6942 4802 6943 4805 6945 4806 6946 4809 6949 4810 6950 4813 6922 4814 6950 4816 6955 4817 6956 4830 6958 4834 6959 4836 6960 4837 6961 4838 6962 4839 6963 4840 6964 4841 6965 4842 6966 4843 6967 4844 6959 4847 6970 4848 6971 4849 6972 4850 6973 4851 6974 4852 6975 4853 6976 4854 6977 4855 6978 4856 6970 4858 6981 4859 6982 4878 6958 4879 6982 4881 6987 4882 6988 4883 6989 4884 6991 4885 6992 4887 6993 4892 6994 4893 6995 4895 6996 4901 6998 4907 6999 4915 7001 4920 7002 4926 7004 4928 7005 4934 7001 4935 7009 4938 7011 4939 7012 4942 6991 4943 7012 4945 7017 4946 7018 4947 7019 4948 7020 4949 7021 4950 7022 4951 7023 4953 7024 4954 7025 4960 7027 4962 7028 4963 7029 4964 7030 4966 7031 4971 7032 4972 7033 4973 7034 4974 7035 4975 7036 4976 7028 4979 7039 4980 7040 4981 7041 4994 7018 4995 7041 4997 7048 4998 7049 4999 7050 5000 7051 5001 7052 5003 7054 5005 7055 5006 7056 5008 7057 5018 7058 5027 7059 5028 7060 5029 7054 5032 7063 5033 7065 5034 7066 5035 7067 5036 7068 5038 7069 5043 7070 5044 7071 5045 7072 5046 7073 5047 7074 5048 7075 5049 7065 5051 7078 5052 7079 5053 7080 5057 7049 5058 7080 5060 7086 5061 7087 5062 7088 5063 7090 5064 7091 5065 7092 5066 7093 5067 7094 5068 7095 5069 7096 5071 7098 5077 7099 5085 7101 5087 7102 5088 7103 5090 7104 5100 7105 5109 7106 5110 7107 5111 7101 5114 7110 5115 7111 5116 7113 5118 7114 5121 7116 5122 7117 5125 7120 5126 7121 5129 7090 5130 7121 5132 7126 5133 7127 5135 7129 5136 7130 5138 7132 5139 7133 5143 7136 5146 7139 5147 7136 5149 7142 5151 7144 5152 7145 5153 7146 5154 7147 5158 7151 5159 7147 5161 7154 5162 7155 5163 7156 5164 7158 5169 7159 5175 7160 5183 7162 5185 7163 5186 7164 5187 7165 5188 7166 5189 7167 5190 7168 5191 7169 5192 7170 5193 7162 5196 7173 5198 7174 5199 7175 5200 7176 5201 7177 5202 7178 5203 7179 5204 7180 5205 7181 5206 7173 5209 7184 5210 7185 5211 7186 5212 7187 5213 7188 5214 7189 5215 7190 5216 7191 5217 7192 5219 7193 5220 7194 5227 7184 5229 7197 5230 7198 5233 7158 5234 7198 5236 7203 5237 7204 5238 7205 5239 7206 5240 7207 5241 7208 5242 7209 5244 7210 5250 7211 5251 7212 5257 7213 5265 7215 5267 7216 5268 7217 5269 7218 5270 7219 5271 7220 5272 7221 5273 7215 5276 7224 5277 7225 5278 7226 5279 7227 5280 7228 5281 7229 5283 7230 5284 7231 5290 7233 5292 7234 5297 7224 5300 7204 5301 7224 5303 7240 5304 7241 5305 7242 5306 7243 5307 7244 5309 7245 5315 7247 5317 7248 5318 7249 5319 7250 5320 7251 5321 7252 5322 7253 5323 7254 5324 7255 5325 7247 5328 7258 5329 7259 5330 7260 5331 7261 5332 7262 5333 7263 5334 7264 5335 7265 5336 7266 5338 7267 5339 7268 5346 7258 5348 7271 5349 7272 5352 7241 5353 7272 5355 7277 5357 7278 5363 7279 5369 7281 5370 7282 5371 7283 5375 7286 5376 7287 5377 7288 5378 7289 5382 7292 5383 7293 5384 7294 5385 7295 5389 7298 5390 7299 5391 7300 5392 7301 5393 7302 5394 7303 5395 7304 5396 7305 5398 7308 5399 7309 5403 7313 5404 7314 5405 7315 5407 7316 5412 7317 5413 7318 5414 7319 5415 7320 5417 7323 5418 7324 5419 7325 5420 7326 5424 7329 5425 7330 5430 7334 5431 7335 5432 7336 5435 7339 5436 7340 5437 7341 5439 7343 5440 7344 5441 7345 5444 7348 5445 7349 5448 7352 5449 7353 5453 7358 5454 7359 5455 7360 5458 7363 5459 7365 5460 7366 5461 7367 5462 7368 5463 7369 5464 7370 5465 7371 5466 7365 5467 7374 5468 7375 5469 7376 5470 7377 5471 7378 5472 7379 5473 7380 5474 7381 5475 7382 5476 7383 5477 7374 5479 7386 5480 7387 5483 7390 5484 7391 5485 7392 5490 7396 5496 7397 5497 7398 5498 7399 5499 7400 5500 7401 5501 7402 5502 7403 5503 7404 5504 7405 5505 7406 5507 7408 5508 7411 5512 7412 5517 7415 5518 7419 5519 7420 5524 7422 5528 7425 5530 7427 5532 7428 5533 7429 5534 7430 5535 7431 5536 7427 5539 7432 5544 7433 5545 7434 5546 7435 5547 7436 5548 7427 5552 7396 5558 0", {"items.rivet", 0, "stats.rivet", 844, "levels.rivet", 1037, "rivet/note.rivet", 1084, "loot.rivet", 1098, "rivet/prelude.rivet", 1281, "hero.rivet", 1303, "chests.rivet", 2010, "craft.rivet", 2206, "party.rivet", 2262, "rivet/hits.rivet", 2499, "foes.rivet", 2560, "gather.rivet", 3528, "fishing.rivet", 3692, "fight.rivet", 3907, "looks.rivet", 4016, "moves.rivet", 4156, "shop.rivet", 4275, "skills.rivet", 4412, "scrolls.rivet", 4702, "writing.rivet", 4876, "trade.rivet", 5066, "rivet/language.rivet", 5436, "rivet/text.rivet", 6063, "screen.rivet", 6206, "world.rivet", 7439, "main.rivet", 7740}, debug.info(1, "l") - 17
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
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local function rivet_int_parse(text: string): number?
	local n = tonumber(text)

	if n ~= nil and n % 1 == 0 and math.abs(n) <= 9007199254740991 then
		return n
	end

	return nil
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

local function rivet_copy(v: any, depth: number): any
	if type(v) ~= "table" then
		return v
	elseif depth > 32 then
		return {}
	end

	local out = {}

	for k, x in v do
		out[k] = rivet_copy(x, depth + 1)
	end

	return out
end

local rivet_row: (any, (any, any, number?) -> (), number?) -> () = nil :: any

local function rivet_made(row: any, instance: Instance)
	if row.made == nil then
		row.made = instance
	elseif row.more == nil then
		row.more = { instance }
	else
		table.insert(row.more, instance)
	end
end

local function rivet_field(row: any, set: (any) -> (), field: string)
	local fields = row.fields

	if fields == nil then
		row.fields = { [field] = set }
	else
		local before = fields[field]

		fields[field] = if before == nil
			then set
			else function(item)
				before(item)
				set(item)
			end
	end
end

local function rivet_rows(owner: Instance, body: () -> (), listed: boolean, copy: string, fields: { [string]: boolean }?, ...: RivetSet)
	local sets = { ... }
	local flat = copy == "flat"
	local rows = {}

	-- Each item's row, or false when the item has two.
	local by_item = {}

	-- What a row made goes, with what follows inside it. When its owner was
	-- destroyed, what is still in the owner went with it.
	local function drop(child: Instance, gone: boolean?)
		if gone then
			local at = child.Parent

			if at == nil or at == owner then
				return
			end
		end

		child:Destroy()
	end

	local function clear(r, gone: boolean?)
		for i = 1, #r do
			r[i]()
		end

		if r.made ~= nil then
			drop(r.made, gone)
		end

		if r.more ~= nil then
			for _, child in r.more do
				drop(child, gone)
			end
		end
	end

	local function run(item: any?, field: string?)
		-- One item's field changed: its row's properties that read it are
		-- set again, and the row stays. Anything else runs the whole list.
		if field ~= nil and fields ~= nil and fields[field] then
			local r = by_item[item]

			if r then
				r.item[field] = if flat then item[field] else rivet_copy(item[field], 1)
				local setters = r.fields
				local set = setters and setters[field]

				if set ~= nil then
					set(item)
				end

				return
			end
		end

		local old, new, taken = rows, {}, {}
		local known = if listed then nil else {}

		if known ~= nil then
			for _, child in owner:GetChildren() do
				known[child] = true
			end
		end

		table.clear(by_item)

		local function keep(r, item)
			by_item[item] = if by_item[item] == nil then r else false
			table.insert(new, r)
		end

		-- A row is kept while its item is the same, and over `enumerate()`
		-- its place too.
		local function row(item: any, make: (any, any, number?) -> (), place: number?)
			local at = #new + 1
			local r = old[at]

			if r ~= nil and not taken[at] and r.place == place and rivet_same(r.item, item) then
				taken[at] = true
				keep(r, item)
				return
			end

			for i, r in old do
				if not taken[i] and r.place == place and rivet_same(r.item, item) then
					taken[i] = true
					keep(r, item)
					return
				end
			end

			r = { item = if flat then table.clone(item) else rivet_copy(item, 0), place = place }
			local outer = rivet_scope
			rivet_scope = r
			make(item, r, place)
			rivet_scope = outer

			if known ~= nil then
				for _, child in owner:GetChildren() do
					if not known[child] then
						known[child] = true
						rivet_made(r, child)
					end
				end
			end

			keep(r, item)
		end

		-- A stop in a row leaves the list as it was before this run.
		local outer, scope = rivet_row, rivet_scope
		rivet_row = row
		local ok, err = pcall(body)
		rivet_row, rivet_scope = outer, scope
		rows = new

		for i, r in old do
			if not taken[i] then
				clear(r)
			end
		end

		if not ok then
			error(err, 0)
		end
	end

	local function stop(gone: boolean?)
		rivet_leave(sets, run)

		for _, r in rows do
			clear(r, gone)
		end

		table.clear(rows)
		table.clear(by_item)
	end

	rivet_join(sets, run)
	run()

	if rivet_scope ~= nil then
		table.insert(rivet_scope, stop)
	end

	rivet_until({
		Disconnect = function()
			stop(true)
		end,
	}, owner)
end

local rivet_shows = {
	rivet_set(), -- note
	rivet_set(), -- bag_open
	rivet_set(), -- stats_open
	rivet_set(), -- picked
	rivet_set(), -- reading
	rivet_set(), -- prompt
	rivet_set(), -- shop_open
	rivet_set(), -- craft_open
	rivet_set(), -- Stack.count
	rivet_set(), -- Stack.item
	rivet_set(), -- Stack.name
	rivet_set(), -- Stack.scrolls
	rivet_set(), -- Stack.story
	rivet_set(), -- Hero.bag
	rivet_set(), -- Hero.gold
	rivet_set(), -- Hero.level
	rivet_set(), -- Hero.points
	rivet_set(), -- Vitals.fallen
	rivet_set(), -- Vitals.stamina
	rivet_set(), -- Vitals.tired
	rivet_set(), -- Offer.gold
	rivet_set(), -- Offer.ready
	rivet_set(), -- Offer.stacks
	rivet_set(), -- Dealing.counting
	rivet_set(), -- Dealing.with_name
	rivet_set(), -- the items of every [Item]
	rivet_set(), -- the items of every [Stack]
	rivet_set(), -- the items of every [string]
	rivet_set(), -- the entries of every [Stat: int]
	rivet_set(), -- Loot.count
	rivet_set(), -- Foe.level
	rivet_set(), -- Foe.health
	rivet_set(), -- Foe.max_health
	rivet_set(), -- Foe.giant
	rivet_set(), -- Keeper.name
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

local function rivet_watch_tag(tag: string, class: string, attribute: string?, set: any)
	local seen = setmetatable({}, { __mode = "k" })

	local function watch(i: Instance)
		if not i:IsA(class) then
			return
		end

		if attribute == nil then
			rivet_show(set)
		elseif not seen[i] then
			seen[i] = true

			i:GetAttributeChangedSignal(attribute):Connect(function()
				rivet_show(set)
			end)
		end
	end

	rivet_tags:GetInstanceAddedSignal(tag):Connect(watch)

	if attribute == nil then
		rivet_tags:GetInstanceRemovedSignal(tag):Connect(watch)
	else
		for _, i in rivet_tags:GetTagged(tag) do
			watch(i)
		end
	end
end

rivet_watch_tag("Loot", "Part", "count", rivet_shows[30])
rivet_watch_tag("Foe", "Part", "level", rivet_shows[31])
rivet_watch_tag("Foe", "Part", "health", rivet_shows[32])
rivet_watch_tag("Foe", "Part", "max_health", rivet_shows[33])
rivet_watch_tag("Foe", "Part", "giant", rivet_shows[34])
rivet_watch_tag("Keeper", "Part", "name", rivet_shows[35])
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

local function rivet_Foe_level(i: Instance): any
	local v = i:GetAttribute("level")

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 1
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

local function rivet_Foe_giant(i: Instance): any
	local v = i:GetAttribute("giant")

	if type(v) == "boolean" then
		return v
	end

	return false
end

local function rivet_Keeper_name(i: Instance): any
	local v = i:GetAttribute("name")

	if type(v) == "string" then
		return v
	end

	return "Shopkeeper"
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

local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return rivet_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local Effect_FullHeal = table.freeze({"FullHeal"})
local Effect_Gold = table.freeze({"Gold"})
local Effect_Rename = table.freeze({"Rename"})
local Effect_Lore = table.freeze({"Lore"})
local Effect_Megaphone = table.freeze({"Megaphone"})
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_pick_up = rivet_remotes:WaitForChild("pick_up")
local remote_yours = rivet_remotes:WaitForChild("yours")
local remote_raise = rivet_remotes:WaitForChild("raise")
local remote_equip = rivet_remotes:WaitForChild("equip")
local remote_unequip = rivet_remotes:WaitForChild("unequip")
local remote_use_item = rivet_remotes:WaitForChild("use_item")
local remote_drop_item = rivet_remotes:WaitForChild("drop_item")
local remote_go_home = rivet_remotes:WaitForChild("go_home")
local remote_leveled = rivet_remotes:WaitForChild("leveled")
local remote_said = rivet_remotes:WaitForChild("said")
local remote_open_chest = rivet_remotes:WaitForChild("open_chest")
local remote_chest_opened = rivet_remotes:WaitForChild("chest_opened")
local remote_craft = rivet_remotes:WaitForChild("craft")
local remote_invite = rivet_remotes:WaitForChild("invite")
local remote_join_party = rivet_remotes:WaitForChild("join_party")
local remote_turn_down = rivet_remotes:WaitForChild("turn_down")
local remote_leave_party = rivet_remotes:WaitForChild("leave_party")
local remote_kick = rivet_remotes:WaitForChild("kick")
local remote_struck = rivet_remotes:WaitForChild("struck")
local remote_line_out = rivet_remotes:WaitForChild("line_out")
local remote_line_in = rivet_remotes:WaitForChild("line_in")
local remote_bobbed = rivet_remotes:WaitForChild("bobbed")
local remote_jumped = rivet_remotes:WaitForChild("jumped")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_sell = rivet_remotes:WaitForChild("sell")
local remote_cast_seen = rivet_remotes:WaitForChild("cast_seen")
local remote_read_scroll = rivet_remotes:WaitForChild("read_scroll")
local remote_scroll_seen = rivet_remotes:WaitForChild("scroll_seen")
local remote_write_on = rivet_remotes:WaitForChild("write_on")
local remote_shout = rivet_remotes:WaitForChild("shout")
rivet_top.remote_ask_trade = rivet_remotes:WaitForChild("ask_trade")
rivet_top.remote_accept_trade = rivet_remotes:WaitForChild("accept_trade")
rivet_top.remote_turn_down_trade = rivet_remotes:WaitForChild("turn_down_trade")
rivet_top.remote_put_up = rivet_remotes:WaitForChild("put_up")
rivet_top.remote_take_down = rivet_remotes:WaitForChild("take_down")
rivet_top.remote_put_up_gold = rivet_remotes:WaitForChild("put_up_gold")
rivet_top.remote_set_ready = rivet_remotes:WaitForChild("set_ready")
rivet_top.remote_cancel_trade = rivet_remotes:WaitForChild("cancel_trade")
local remote_input_Fight_attack = rivet_remotes:WaitForChild("input Fight.attack")
local remote_input_Move_run = rivet_remotes:WaitForChild("input Move.run")
local remote_input_Cast_regenerate = rivet_remotes:WaitForChild("input Cast.regenerate")
local remote_input_Cast_slam = rivet_remotes:WaitForChild("input Cast.slam")
local rivet_reply = rivet_remotes:WaitForChild("rivet reply")
local rivet_ask

do
	local waiting, count = {}, 0

	rivet_reply.OnClientEvent:Connect(function(n: number, ok: boolean?, value: any?)
		local thread = waiting[n]
		waiting[n] = nil

		if thread ~= nil and coroutine.status(thread) == "suspended" then
			task.spawn(thread, ok, value)
		end
	end)

	function rivet_ask(remote: RemoteEvent, name: string, ...: any): any
		count += 1
		local n = count
		waiting[n] = coroutine.running()
		remote:FireServer(n, ...)
		local ok, value = coroutine.yield()

		if ok == true then
			return value
		elseif ok == false then
			error(`the server stopped in the remote \`{name}\``, 2)
		end

		error(`the server dropped this call to \`{name}\`: a value it would not take, or a call past its limit`, 2)
	end
end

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

	function rivet_pack.raise(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.equip(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.unequip(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.use_item(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.drop_item(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_unpack.leveled(b, x)
		local len, at = buffer.len(b), 0
		local xn = 0
		xn += 1
		local a1 = x[xn]
		local a2
		a2, at = readint(b, at, len)
		return a1, a2
	end

	function rivet_pack.craft(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end

	function rivet_pack.buy(a1, a2)
		local at = 0
		buffer.writeu8(out, at, a1)
		at += 1
		at = int(at, a2)
		return taken(at)
	end

	function rivet_pack.sell(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	function rivet_unpack.cast_seen(b, x)
		local at = 0
		local a1 = buffer.readu8(b, at)
		local a2 = vector.create(buffer.readf32(b, at + 1), buffer.readf32(b, at + 5), buffer.readf32(b, at + 9))
		local a3 = buffer.readf64(b, at + 13)
		return a1, a2, a3
	end

	function rivet_pack.read_scroll(a1, a2)
		local at = 0
		at = int(at, a1)
		local c1 = a2[1]
		buffer.writeu8(out, at, if c1 == "Bag" then 0 else 1)
		at += 1

		if c1 == "Bag" then
			at = int(at, a2[2])
		elseif c1 == "Worn" then
			buffer.writeu8(out, at, a2[2])
			at += 1
		end

		return taken(at)
	end

	function rivet_pack.write_on(a1, a2, a3)
		local at = 0
		at = int(at, a1)
		local c1 = a2[1]
		buffer.writeu8(out, at, if c1 == "Bag" then 0 else 1)
		at += 1

		if c1 == "Bag" then
			at = int(at, a2[2])
		elseif c1 == "Worn" then
			buffer.writeu8(out, at, a2[2])
			at += 1
		end

		at = str(at, a3)
		return taken(at)
	end

	function rivet_pack.shout(a1, a2)
		local at = 0
		at = int(at, a1)
		at = str(at, a2)
		return taken(at)
	end

	function rivet_pack.put_up(a1, a2)
		local at = 0
		at = int(at, a1)
		at = int(at, a2)
		return taken(at)
	end

	function rivet_pack.take_down(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.put_up_gold(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end
end

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

local function rivet_input(name: string, actions: { any })
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]

		action.Type = Enum.InputActionType[a[2]]

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					remote:FireServer()
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					remote:FireServer(v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local rivet_aim_input = game:GetService("UserInputService")
local rivet_aim_taps = {}

local rivet_aim_dotted = false

local function rivet_aim_through(ray: Ray)
	local params = RaycastParams.new()
	local player = game:GetService("Players").LocalPlayer

	local character = player and player.Character

	if character ~= nil then
		params.FilterDescendantsInstances = { character }
	end

	local found = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)

	if found ~= nil then
		return { at = found.Position, part = found.Instance }
	end

	return { at = ray.Origin + ray.Direction * 1000, part = nil }
end

local function rivet_aim_now()
	local camera = workspace.CurrentCamera

	if rivet_aim_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_aim_input:GetMouseLocation()
		return rivet_aim_through(camera:ViewportPointToRay(mouse.X, mouse.Y))
	end

	local size = camera.ViewportSize
	return rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
end

local function rivet_aim_dot()
	if rivet_aim_dotted then
		return
	end

	rivet_aim_dotted = true
	local player = game:GetService("Players").LocalPlayer

	local gui = player and player:WaitForChild("PlayerGui", math.huge)

	if gui == nil then
		return
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "Rivet aim"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true

	screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad

	rivet_aim_input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		screen.Enabled = rivet_aim_input.PreferredInput == Enum.PreferredInput.Gamepad
	end)

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = dot
	local edge = Instance.new("UIStroke")
	edge.Thickness = 1.5
	edge.Color = Color3.new(0, 0, 0)
	edge.Parent = dot
	dot.Parent = screen
	screen.Parent = gui
end

local function rivet_aims(context: InputContext, actions: { [string]: InputAction }, defs: { any })
	local out = {}
	local aims = {}

	local picked = nil

	local function shade()
		for _, a in aims do
			if a.button ~= nil then
				a.button.BackgroundTransparency = if a == (picked or aims[1]) then 0.1 else 0.45
			end
		end
	end

	for _, d in defs do
		local action = actions[d[1]]
		local text, hears, remote = d[2], d[3], d[4]
		local list = {}

		local pressed = {}

		function pressed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })
			return c
		end

		out[d[1]] = pressed
		local tap = Instance.new("InputBinding")
		tap.Name = "Tap"
		tap.Type = Enum.InputBindingType.Scriptable
		tap.Parent = action
		local aim = { action = action, tap = tap }

		table.insert(aims, aim)

		action.Pressed:Connect(function()
			local t = rivet_aim_taps[action]
			rivet_aim_taps[action] = nil

			local where = if t ~= nil and os.clock() - t[2] < 0.5 then t[1] else rivet_aim_now()

			for _, h in table.clone(list) do
				if h[1].Connected then
					task.spawn(h[2], where)
				end
			end
		end)

		if remote ~= nil then
			if hears == "presses" then
				pressed:Connect(function(where)
					remote:FireServer(where.at, where.part)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					remote:FireServer()
				end)
			else
				pressed:Connect(function(where)
					remote:FireServer(true, where.at, where.part)
				end)

				action.Released:Connect(function()
					remote:FireServer(false)
				end)
			end
		end

		if text ~= nil then
			task.spawn(function()
				local holder = {}
				rivet_touch_button(text, holder)

				aim.button = holder.UIButton

				if aim.button ~= nil then
					aim.button.Activated:Connect(function()
						picked = aim
						shade()
					end)

					shade()
				end
			end)
		end
	end

	rivet_aim_input.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		local aim = picked or aims[1]

		if processed or aim == nil or not context.Enabled or not aim.action.Enabled then
			return
		end

		local camera = workspace.CurrentCamera
		rivet_aim_taps[aim.action] = { rivet_aim_through(camera:ScreenPointToRay(position.X, position.Y)), os.clock() }
		aim.tap:Fire(true)
		aim.tap:Fire(false)
	end)

	task.spawn(rivet_aim_dot)
	return out
end

local input_Fight, input_Fight_actions = rivet_input("Fight", {
	{ "attack", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, nil },
})

local input_Fight_aims = rivet_aims(input_Fight, input_Fight_actions, {
	{ "attack", nil, "presses", remote_input_Fight_attack },
})

local input_Move, input_Move_actions = rivet_input("Move", {
	{ "run", "Bool", { { KeyCode = Enum.KeyCode.LeftShift }, { KeyCode = Enum.KeyCode.ButtonL3 } }, "Run", "changes", remote_input_Move_run },
})

local input_Cast, input_Cast_actions = rivet_input("Cast", {
	{ "regenerate", "Bool", { { KeyCode = Enum.KeyCode.One }, { KeyCode = Enum.KeyCode.ButtonL1 } }, "Heal", "presses", remote_input_Cast_regenerate },
	{ "slam", "Bool", { { KeyCode = Enum.KeyCode.Two }, { KeyCode = Enum.KeyCode.ButtonR1 } }, "Slam", "presses", remote_input_Cast_slam },
})

local input_Menus, input_Menus_actions = rivet_input("Menus", {
	{ "bag", "Bool", { { KeyCode = Enum.KeyCode.B }, { KeyCode = Enum.KeyCode.ButtonY } }, "Bag" },
	{ "stats", "Bool", { { KeyCode = Enum.KeyCode.C }, { KeyCode = Enum.KeyCode.ButtonX } }, "Stats" },
	{ "craft", "Bool", { { KeyCode = Enum.KeyCode.V }, { KeyCode = Enum.KeyCode.DPadUp } }, "Craft" },
})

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

local function rivet_merge(shape: any, old: any, new: any): any
	if type(shape) ~= "table" or shape.cases then
		return new
	elseif shape.maybe then
		if new == nil then
			return nil
		end

		return rivet_merge(shape.maybe, old, new)
	elseif type(old) ~= "table" or type(new) ~= "table" then
		return new
	elseif shape.list then
		local n = #old

		for i, item in new do
			old[i] = rivet_merge(shape.list, old[i], item)
		end

		for i = #new + 1, n do
			old[i] = nil
		end
	elseif shape.map or shape.set then
		for k in old do
			if new[k] == nil then
				old[k] = nil
			end
		end

		for k, item in new do
			old[k] = if shape.set then true else rivet_merge(shape.map, old[k], item)
		end
	else
		for _, field in shape.fields do
			old[field[1]] = rivet_merge(field[2], old[field[1]], new[field[1]])
		end
	end

	return old
end

local function rivet_mine(name: string, fresh: () -> any, fields: { any }, ...: RivetSet)
	local shows = { ... }
	local mine = { record = fresh() }
	local remote = game:GetService("ReplicatedStorage"):WaitForChild("RivetSaved"):WaitForChild(name)

	remote.OnClientEvent:Connect(function(raw)
		if type(raw) ~= "table" then
			return
		end

		local record = mine.record
		local gone = raw["-nil"]

		for _, field in fields do
			local v = raw[field[1]]

			if v == nil and type(gone) == "table" and type(field[2]) == "table" and field[2].maybe
				and table.find(gone, field[1]) then
				record[field[1]] = nil
			elseif v ~= nil then
				local fits, value = rivet_decode(field[2], v)

				if fits then
					record[field[1]] = rivet_merge(field[2], record[field[1]], value)
				end
			end
		end

		rivet_show_sets(nil, nil, table.unpack(shows))
	end)

	return mine
end

local rivet_shape_Stats = {}
local rivet_shape_Stack = {}
local rivet_shape_Offer = {}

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

local function _24()
	return {}
end

local function _25()
	return 0
end

local function _26()
	return ""
end

local function _27()
	return ""
end

rivet_shape_Stack.fields = {
	{"item", {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}, nil},
	{"count", "int", _23},
	{"scrolls", {list = {cases = {"ArmorScroll", "HeadgearScroll", "WeaponScroll", "RedApple", "Arrow", "ChickenEgg", "ChickenFeather", "ChickenLeg", "Mushcoin", "CopperAxe", "CopperOre", "CopperPickaxe", "CopperSword", "Fish", "FryingPan", "RedPotion", "HogHeaddress", "HogMeat", "HogTuskDagger", "IronOre", "InkAndQuill", "NameTag", "LeatherTunic", "BluePotion", "Megaphone", "ElderBeard", "MushroomHat", "RedMushroom", "MushroomSoup", "MushroomSpore", "OakAxe", "OakPickaxe", "OakPolearm", "OakWood", "Pear", "RuneMushtown", "RuneNilgarf", "RustyDagger", "OakShoulderPads", "PotsAndPans", "Stick", "StoneAxe", "StonePickaxe", "Stone", "OakBow", "OakClub", "OakDagger", "OldFishingRod", "OakSword", "WornBoots", "YellowPufferfish"}}}, _24},
	{"failed", "int", _25},
	{"name", "string", _26},
	{"story", "string", _27},
}

local function _28()
	return 0
end

local function _29()
	return {}
end

local function _30()
	return false
end

rivet_shape_Offer.fields = {
	{"gold", "int", _28},
	{"stacks", {list = rivet_shape_Stack}, _29},
	{"ready", "bool", _30},
}

local Hero = rivet_mine("Hero", function()
	return {level = 1, exp = 0, gold = 10, points = {}, bag = {}, gear = {[0] = {item = 40, count = 1, scrolls = {}, failed = 0, name = "", story = ""}}, last_spot = nil, chests = {}}
end, {
	{"level", "int", nil},
	{"exp", "number", nil},
	{"gold", "int", nil},
	{"points", {key = {cases = {"Str", "Int", "Dex", "Vit", "Damage", "Defense", "MaxHealth", "MaxMana", "CriticalStrikeChance", "Jump", "Stamina", "Woodcutting", "Mining", "Luck"}}, map = "int"}, nil},
	{"bag", {list = rivet_shape_Stack}, nil},
	{"gear", {key = {cases = {"Weapon", "Head", "Upper", "Lower", "Offhand", "Ammo"}}, map = rivet_shape_Stack}, nil},
	{"last_spot", {maybe = "Vector3"}, nil},
	{"chests", {key = "string", map = "int"}, nil},
}, rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[14], rivet_shows[15], rivet_shows[16], rivet_shows[17], rivet_shows[26], rivet_shows[27], rivet_shows[29])

local Vitals = rivet_mine("Vitals", function()
	return {stats = {level = 1, str = 0, int = 0, dex = 0, vit = 0, damage = 0, defense = 0, max_health = 20, max_mana = 5, health_regen = 0.74, mana_regen = 1.035, attack_speed = 0, critical_chance = 0, block_chance = 0, jump = 75, walk_speed = 18, stamina = 3, luck = 1, greed = 1, wisdom = 1, woodcutting = 1, mining = 1}, mana = 5, fallen = false, stamina = 3, tired = false}
end, {
	{"stats", rivet_shape_Stats, nil},
	{"mana", "number", nil},
	{"fallen", "bool", nil},
	{"stamina", "number", nil},
	{"tired", "bool", nil},
}, rivet_shows[18], rivet_shows[19], rivet_shows[20])

local Partying = rivet_mine("Partying", function()
	return {names = {}, ids = {}, invite_from = ""}
end, {
	{"names", {list = "string"}, nil},
	{"ids", {list = "int"}, nil},
	{"invite_from", "string", nil},
}, rivet_shows[28])

local Casting = rivet_mine("Casting", function()
	return {cooling = {}}
end, {
	{"cooling", {key = {cases = {"Regeneration", "GroundSlam"}}, set = true}, nil},
})

local Dealing = rivet_mine("Dealing", function()
	return {asked_from = "", with_name = "", mine = {gold = 0, stacks = {}, ready = false}, theirs = {gold = 0, stacks = {}, ready = false}, counting = false}
end, {
	{"asked_from", "string", nil},
	{"with_name", "string", nil},
	{"mine", rivet_shape_Offer, nil},
	{"theirs", rivet_shape_Offer, nil},
	{"counting", "bool", nil},
}, rivet_shows[9], rivet_shows[10], rivet_shows[11], rivet_shows[12], rivet_shows[13], rivet_shows[21], rivet_shows[22], rivet_shows[23], rivet_shows[24], rivet_shows[25], rivet_shows[26], rivet_shows[27])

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
	local _31 = self[1]

	if _31 == "Heal" or _31 == "FullHeal" or _31 == "Feast" or _31 == "Poison" or _31 == "Rune" then
		return true
	else
		return false
	end
end

function rivet_top.Effect_scroll(self: {any})
	local _32 = self[1]

	if _32 == "Scroll" then
		return true
	else
		return false
	end
end

@native function rivet_top.Item_info(self: number)
	if self == 0 then
		return {name = "Basic Armor DEF Scroll (100%)", about = "A magical scroll that has the ability to increase an armor's defense.", rarity = 1, icon = "rbxassetid://2528903584", bonus = {[5] = 1}, effect = {"Scroll", 2, 1}, buy = 12000, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, upgrade = {}, stack = 1, recipe = {}}
	elseif self == 1 then
		return {name = "Basic Headgear Scroll (100%)", about = "A magical scroll that has the ability to increase a headgear's stats.", rarity = 1, icon = "rbxassetid://2528903584", effect = {"Scroll", 1, 1}, buy = 10000, sell = 700, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1, recipe = {}}
	elseif self == 2 then
		return {name = "Basic Weapon ATK Scroll (100%)", about = "A magical scroll that has the ability to increase a weapon's attack power.", rarity = 1, icon = "rbxassetid://2528903584", bonus = {[4] = 1}, effect = {"Scroll", 0, 1}, buy = 15000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, upgrade = {}, stack = 1, recipe = {}}
	elseif self == 3 then
		return {name = "Red Apple", about = "A crisp apple fresh from the tree.", icon = "rbxassetid://4574376530", effect = {"Heal", 30, 0}, stack = 44, buy = 200, sell = 50, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 4 then
		return {name = "Arrow", about = "For shooting things.", icon = "rbxassetid://2744225103", slot = 5, gear = 9, stack = 999, recipe = {[33] = 1, [43] = 1, [6] = 1}, buy = 10, sell = 3, rarity = 0, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil}
	elseif self == 5 then
		return {name = "Chicken Egg", about = "Makes for a great breakfast.", icon = "rbxassetid://4635646183", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 6 then
		return {name = "Chicken Feather", about = "Plucked fresh from the source.", icon = "rbxassetid://4635643200", stack = 99, buy = 150, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 7 then
		return {name = "Chicken Leg", about = "A rare treat.", icon = "rbxassetid://5048073993", effect = {"Heal", 30, 0}, stack = 16, buy = 1000, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 8 then
		return {name = "Mushcoin", about = "The main currency of Vesteria", icon = "rbxassetid://2535600080", effect = Effect_Gold, stack = 99, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}, buy = 0, sell = 0}
	elseif self == 9 then
		return {name = "Copper Axe", about = "A smelted bronze axe with a smoothed frame.", icon = "rbxassetid://5344159593", slot = 0, gear = 4, min_level = 5, damage = 6, bonus = {[11] = 7}, recipe = {[33] = 20, [10] = 20}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 10 then
		return {name = "Copper Ore", about = "An ore of shiny copper that is used in many recipes.", icon = "rbxassetid://5429389124", stack = 99, buy = 2500, sell = 250, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 11 then
		return {name = "Copper Pickaxe", about = "A smelted bronze pickaxe with a smoothed frame.", icon = "rbxassetid://5344159326", slot = 0, gear = 5, min_level = 5, damage = 6, bonus = {[12] = 7}, recipe = {[33] = 20, [10] = 20}, buy = 2000, sell = 700, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 12 then
		return {name = "Copper Sword", about = "A large sword forged from copper. It's not the strongest, but at least it's not falling apart.", icon = "rbxassetid://2528903917", slot = 0, gear = 0, min_level = 7, damage = 9, attack_speed = 3, recipe = {[10] = 30}, buy = 2000, sell = 1000, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1}
	elseif self == 13 then
		return {name = "Fresh Fish", about = "A tasty freshly-caught fish that restores 100 HP & MP.", icon = "rbxassetid://2528901664", effect = {"Heal", 100, 100}, stack = 99, buy = 300, sell = 80, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 14 then
		return {name = "Frying Pan", about = "You have to break a few eggs to make an omelette.", icon = "rbxassetid://4906325480", slot = 0, gear = 0, min_level = 6, damage = 7, attack_speed = 3, buy = 1300, sell = 400, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 15 then
		return {name = "Red Potion", about = "A vibrant potion", icon = "rbxassetid://2528902180", effect = {"Heal", 25, 0}, stack = 32, buy = 50, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 16 then
		return {name = "Hog Headdress", about = "Some hunters like to wear the remains of their enemies for good luck.", rarity = 1, icon = "rbxassetid://4899219006", slot = 1, gear = 7, min_level = 15, bonus = {[6] = 10, [13] = 1}, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, recipe = {}, buy = 0, sell = 0}
	elseif self == 17 then
		return {name = "Hog Meat", about = "Mmm, fresh hog. Restores 70 HP and boosts Attack for 3 minutes.", icon = "rbxassetid://3164395419", effect = {"Feast", 70, 4, 5, 180}, stack = 32, buy = 2000, sell = 200, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 18 then
		return {name = "Hog Tusk Dagger", about = "Not in a hog's face, but still used for stabbing.", rarity = 1, icon = "rbxassetid://4899155150", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.07}, buy = 800, sell = 160, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 19 then
		return {name = "Iron Ore", about = "Rock rich in iron. Somehow the exposed metal hasn't rusted.", icon = "rbxassetid://4849612961", stack = 99, buy = 150, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 20 then
		return {name = "Ink & Quill", about = "Add a line of custom lore description to your equipment.", rarity = 2, icon = "rbxassetid://2856319694", effect = Effect_Lore, buy = 1000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1, recipe = {}}
	elseif self == 21 then
		return {name = "Name Tag", about = "Give a piece of equipment a special name.", rarity = 2, icon = "rbxassetid://2858147882", effect = Effect_Rename, buy = 2000000, sell = 1000, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, stack = 1, recipe = {}}
	elseif self == 22 then
		return {name = "Leather Tunic", about = "A small tunic made of rough leather. Any protection is better than nothing.", icon = "rbxassetid://4054263398", slot = 2, gear = 8, min_level = 1, bonus = {[5] = 1}, buy = 50, sell = 40, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 23 then
		return {name = "Blue Potion", about = "A magical potion", icon = "rbxassetid://2528903811", effect = {"Heal", 0, 50}, stack = 32, buy = 70, sell = 30, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 24 then
		return {name = "Megaphone", about = "Send a message to all online Vesteria players.", rarity = 2, icon = "rbxassetid://3109212291", effect = Effect_Megaphone, stack = 99, buy = 2500, sell = 400, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 25 then
		return {name = "Elder Beard", about = "A beard stolen from an Elder Shroom", icon = "rbxassetid://2528901939", stack = 99, buy = 100, sell = 20, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 26 then
		return {name = "Mushroom Hat", about = "A unique mushroom-shaped hat found in the Mushroom Forest.", icon = "rbxassetid://2539157198", slot = 1, gear = 7, min_level = 5, bonus = {[9] = 10}, upgrade = {[9] = 1}, buy = 5000, sell = 1000, rarity = 0, damage = 0, attack_speed = nil, effect = nil, stack = 1, recipe = {}}
	elseif self == 27 then
		return {name = "Red Mushroom", about = "A little red mushroom dropped by a felled Shroom", icon = "rbxassetid://2528902146", stack = 99, sell = 15, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}, buy = 0}
	elseif self == 28 then
		return {name = "Mushroom Soup", about = "A hearty bowl of delicious mushroom soup. Fully recovers all HP and MP.", icon = "rbxassetid://3164341819", effect = Effect_FullHeal, stack = 8, buy = 50000, sell = 5000, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 29 then
		return {name = "Mushroom Spore", about = "A clump of spores dropped by a defeated Baby Shroom", icon = "rbxassetid://2538834712", stack = 99, buy = 100, sell = 10, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 30 then
		return {name = "Oak Axe", about = "A shoddy wooden axe that still gets the job done.", icon = "rbxassetid://5344158782", slot = 0, gear = 4, min_level = 1, damage = 2, bonus = {[11] = 3}, recipe = {[33] = 10}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 31 then
		return {name = "Oak Pickaxe", about = "A shoddy wooden pickaxe that still gets the job done.", icon = "rbxassetid://5344159105", slot = 0, gear = 5, min_level = 1, damage = 2, bonus = {[12] = 3}, recipe = {[33] = 10}, buy = 200, sell = 150, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 32 then
		return {name = "Oak Polearm", about = "A sturdy polearm made from great oak. Great at felling large groups of monsters.", icon = "rbxassetid://2528901964", slot = 0, gear = 2, min_level = 6, damage = 11, attack_speed = 2, buy = 1500, sell = 450, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 33 then
		return {name = "Oak Wood", about = "The oak is well-known for its sturdy wood that is used in many recipes.", icon = "rbxassetid://5319820628", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 34 then
		return {name = "Pear", about = "A ripe pear bustling with flavor.", icon = "rbxassetid://2661683979", effect = {"Feast", 50, 10, 1, 60}, stack = 44, buy = 500, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 35 then
		return {name = "Mushtown Rune", about = "A magical gemstone that can be used to return to Mushtown.", icon = "rbxassetid://2747737875", effect = {"Rune", "Mushtown"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 36 then
		return {name = "Nilgarf Rune", about = "A magical gemstone that can be used to return to Nilgarf.", icon = "rbxassetid://3185379989", effect = {"Rune", "Nilgarf"}, stack = 99, buy = 4000, sell = 300, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	elseif self == 37 then
		return {name = "Rusty Dagger", about = "Give your enemies little tetanus kisses.", icon = "rbxassetid://2528902431", slot = 0, gear = 1, min_level = 6, damage = 4, attack_speed = 5, bonus = {[8] = 0.08}, buy = 1500, sell = 600, rarity = 0, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 38 then
		return {name = "Oak Shoulder Pads", about = "Wooden protection that's quite effective against soft targets.", icon = "rbxassetid://2528902858", slot = 2, gear = 8, min_level = 3, bonus = {[5] = 2}, buy = 400, sell = 200, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 39 then
		return {name = "Pots and Pans", about = "It might not be metal plate, but you're getting there.", icon = "rbxassetid://4778835694", slot = 2, gear = 8, min_level = 5, bonus = {[5] = 3}, buy = 2000, sell = 400, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 40 then
		return {name = "Stick", about = "A particularly crisp stick.", icon = "rbxassetid://2528902878", slot = 0, gear = 0, min_level = 1, damage = 1, attack_speed = 3, buy = 100, sell = 20, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 41 then
		return {name = "Stone Axe", about = "A sharp stone axe built on a sturdier oak frame.", icon = "rbxassetid://5344159446", slot = 0, gear = 4, min_level = 3, damage = 4, bonus = {[11] = 5}, recipe = {[33] = 20, [43] = 20}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 42 then
		return {name = "Stone Pickaxe", about = "A sharp stone pickaxe built on a sturdier oak frame.", icon = "rbxassetid://5344159226", slot = 0, gear = 5, min_level = 3, damage = 4, bonus = {[12] = 5}, recipe = {[33] = 20, [43] = 20}, buy = 500, sell = 300, rarity = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1}
	elseif self == 43 then
		return {name = "Stone", about = "A chunk of rock that is used in many recipes.", icon = "rbxassetid://5431762747", stack = 99, buy = 1000, sell = 100, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, recipe = {}}
	elseif self == 44 then
		return {name = "Oak Bow", about = "For those who prefer to fight from afar.", icon = "rbxassetid://2744225022", slot = 0, gear = 3, min_level = 4, damage = 4, attack_speed = 2, buy = 900, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 45 then
		return {name = "Oak Club", about = "A heavy wooden club", icon = "rbxassetid://2528902806", slot = 0, gear = 0, min_level = 2, damage = 3, attack_speed = 3, buy = 200, sell = 150, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 46 then
		return {name = "Oak Dagger", about = "A small wooden blade that can be swung very quickly.", icon = "rbxassetid://2528902839", slot = 0, gear = 1, min_level = 4, damage = 3, attack_speed = 5, bonus = {[8] = 0.05}, buy = 700, sell = 160, rarity = 0, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 47 then
		return {name = "Old Fishing Rod", about = "An ancient rod once used to catch fish.", icon = "rbxassetid://2544830441", slot = 0, gear = 6, min_level = 3, damage = 26, buy = 400, sell = 150, rarity = 0, attack_speed = nil, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 48 then
		return {name = "Oak Sword", about = "A wooden apprentice sword.", icon = "rbxassetid://2528902907", slot = 0, gear = 0, min_level = 4, damage = 5, attack_speed = 3, buy = 800, sell = 160, rarity = 0, bonus = {}, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	elseif self == 49 then
		return {name = "Worn Boots", about = "A pair of hand-me-down leather boots to help you run longer.", icon = "rbxassetid://3377146671", slot = 3, gear = 8, min_level = 2, bonus = {[10] = 1}, buy = 8000, sell = 1500, rarity = 0, damage = 0, attack_speed = nil, upgrade = {}, effect = nil, stack = 1, recipe = {}}
	else
		return {name = "Yellow Pufferfish", about = "You probably don't want to eat this fish.", icon = "rbxassetid://2539240983", effect = {"Poison", 500}, stack = 99, buy = 1000, sell = 500, rarity = 0, slot = nil, gear = nil, min_level = 1, damage = 0, attack_speed = nil, bonus = {}, upgrade = {}, recipe = {}}
	end
end

function rivet_top.exp_for_level(level: number)
	return 7 + 5 * (level - 2) + 4 * (level - 2) ^ 2
end

@native function rivet_top.exp_to_next_level(level: number)
	return rivet_top.exp_for_level(level + 1)
end

function rivet_top.stat_points(level: number)
	return 3 * (level - 1)
end

rivet_top.note = ""
rivet_top.notes = 0

@native local function tell(text: string)
	rivet_top.note = text
	rivet_show(rivet_shows[1])
	rivet_top.notes += 1
	local this_note: number = rivet_top.notes

	task.delay(4, rivet_thread("`after` at rivet/note.rivet:9", function()
		if rivet_top.notes == this_note then
			rivet_top.note = ""
			rivet_show(rivet_shows[1])
		end
	end, true))
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))
rivet_top.shown = {}

@native local function yours(loot)
	if rivet_top.shown[loot] ~= nil then
		return
	end

	rivet_top.shown[loot] = true
	local info: {any} = rivet_top.Item_info(rivet_Loot_item(loot))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Pick up"

	local function _33()
		local loot_count: number = rivet_Loot_count(loot)

		if loot_count > 1 then
			prompt.ObjectText = `{info.name} x{loot_count}`
		else
			prompt.ObjectText = info.name
		end
	end

	rivet_follow(prompt, _33, rivet_shows[30])
	prompt.MaxActivationDistance = 10
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.Parent = loot
	local billboardgui = Instance.new("BillboardGui")
	billboardgui.Size = UDim2.new(0, 36, 0, 36)
	billboardgui.StudsOffset = Vector3.new(0, 1.6, 0)
	billboardgui.MaxDistance = 60

	do
		do
			local _34 = Instance.new("ImageLabel")
			_34.Size = UDim2.new(1, 0, 1, 0)
			_34.BackgroundTransparency = 1
			_34.Image = info.icon
			_34.Parent = billboardgui
		end
	end

	billboardgui.Parent = loot

	prompt.Triggered:Connect(rivet_thread("`on` at loot.rivet:156", function()
		if rivet_ask(remote_pick_up, "pick_up", loot) then
			prompt:Destroy()
		end
	end))
end

remote_yours.OnClientEvent:Connect(rivet_thread("remote `yours`", yours, true))

@native function rivet_top.Stack_plain(self: {any})
	return #self.scrolls == 0 and self.failed == 0 and self.name == "" and self.story == ""
end

function rivet_top.Stack_title(self: {any})
	local self_name: string = self.name
	return if self_name ~= "" then self_name else rivet_top.Item_info(self.item).name
end

@native function rivet_top.Hero_points_left(self: {any})
	local spent: number = 0

	for _, by: number in self.points do
		spent += by
	end

	return rivet_top.stat_points(self.level) - spent
end

@native function rivet_top.held(bag: {any}, item: number)
	local count_: number = 0

	for _, stack: {any} in bag do
		if stack.item == item and rivet_top.Stack_plain(stack) then
			count_ = count_ + stack.count
		end
	end

	return count_
end

local function leveled(who, level: number)
	rivet_top.say_in_chat(`{who.Name} has reached Lvl.{level}!`)
	local root
	local it_________ = rivet_as_kids(who.Character, rivet_kids_Character, false)

	if it_________ ~= nil then
		root = rivet_child_sure(it_________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.new(0, 220, 0, 60)
	sign.StudsOffset = Vector3.new(0, 4, 0)
	sign.AlwaysOnTop = true
	sign.Adornee = root

	do
		do
			local _35 = Instance.new("TextLabel")
			_35.Size = UDim2.new(1, 0, 1, 0)
			_35.BackgroundTransparency = 1
			_35.Text = "LEVEL UP!"
			_35.TextColor3 = Color3.fromRGB(255, 219, 12)
			_35.TextStrokeTransparency = 0
			_35.Font = Enum.Font.SourceSansBold
			_35.TextScaled = true
			_35.Parent = sign
		end
	end

	sign.Parent = root

	task.delay(3, rivet_thread("`after` at hero.rivet:506", function()
		sign:Destroy()
	end, true))
end

remote_leveled.OnClientEvent:Connect(rivet_thread("remote `leveled`", function(...)
	leveled(rivet_unpack.leveled(...))
end, true))

local function said(text: string)
	rivet_top.say_in_chat(text)
end

remote_said.OnClientEvent:Connect(rivet_thread("remote `said`", said, true))

function rivet_top.say_in_chat(text: string)
	local channels = TextChatService:FindFirstChild("TextChannels")

	if channels == nil then
		return
	end

	local general = channels:FindFirstChild("RBXGeneral")

	if general ~= nil and not general:IsA("TextChannel") then
		general = nil
	end

	if general == nil then
		return
	end

	general:DisplaySystemMessage(text)
end

local function chest_opened(chest_)
	local lid = chest_:FindFirstChild("Lid")

	if lid ~= nil and not lid:IsA("BasePart") then
		lid = nil
	end

	if lid == nil then
		return
	end

	local shut: CFrame = lid.CFrame
	local clock: number = 0

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at chests.rivet:157", @native function(dt: number)
		clock = math.min(clock + dt * 3, 1)
		lid.CFrame = shut * CFrame.new(0, 0, lid.Size.Z / 2) * CFrame.Angles(-math.rad(100) * clock, 0, 0) * CFrame.new(0, 0, -lid.Size.Z / 2)
	end, true)), lid)

	task.delay(1800, rivet_thread("`after` at chests.rivet:162", function()
		lid.CFrame = shut
	end, true))
end

remote_chest_opened.OnClientEvent:Connect(rivet_thread("remote `chest_opened`", chest_opened, true))

function rivet_top.craftable()
	local _36 = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50}
	local _37 = {}
	local _38 = 0

	for _, item: number in _36 do
		if next(rivet_top.Item_info(item).recipe) ~= nil then
			_38 += 1
			_37[_38] = item
		end
	end

	return _37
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

local function struck(at: vector, damage: number, critical: boolean, blocked: boolean)
	local anchor = Instance.new("Part")
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false

	do
		local billboardgui_ = Instance.new("BillboardGui")
		billboardgui_.Size = UDim2.new(0, 80, 0, 40)
		billboardgui_.AlwaysOnTop = true

		do
			do
				local _39 = Instance.new("TextLabel")
				_39.Size = UDim2.new(1, 0, 1, 0)
				_39.BackgroundTransparency = 1
				local _40

				if blocked then
					local _41 = math.floor(damage)
					if _41 * 0 ~= 0 then rivet_whole("math.floor") end
					_40 = `{_41} block`
				else
					local _42 = math.floor(damage)
					if _42 * 0 ~= 0 then rivet_whole("math.floor") end
					_40 = `{_42}`
				end

				_39.Text = _40
				_39.TextColor3 = if critical then Color3.fromRGB(255, 200, 40) else Color3.fromRGB(255, 255, 255)
				_39.TextStrokeTransparency = 0
				_39.Font = Enum.Font.SourceSansBold
				_39.TextScaled = true
				_39.Parent = billboardgui_
			end
		end

		billboardgui_.Parent = anchor
	end

	anchor.Parent = workspace

	task.delay(0.8, rivet_thread("`after` at foes.rivet:895", function()
		anchor:Destroy()
	end, true))
end

remote_struck.OnClientEvent:Connect(rivet_thread("remote `struck`", struck, true))
rivet_top.bobber = nil

local function line_out(at: vector)
	local it__________________________ = rivet_top.bobber

	if it__________________________ ~= nil then
		it__________________________:Destroy()
	end

	local _43 = Instance.new("Part")
	_43.Name = "Bobber"
	_43.Shape = Enum.PartType.Ball
	_43.Size = Vector3.new(0.8, 0.8, 0.8)
	_43.CFrame = CFrame.new(at)
	_43.Color = Color3.fromRGB(230, 60, 50)
	_43.Material = Enum.Material.SmoothPlastic
	_43.Anchored = true
	_43.CanCollide = false
	_43.CanQuery = false
	_43.Parent = workspace
	rivet_top.bobber = _43
end

remote_line_out.OnClientEvent:Connect(rivet_thread("remote `line_out`", line_out, true))

local function line_in()
	local it___________________________ = rivet_top.bobber

	if it___________________________ ~= nil then
		it___________________________:Destroy()
	end

	rivet_top.bobber = nil
end

remote_line_in.OnClientEvent:Connect(rivet_thread("remote `line_in`", line_in, true))

local function bobbed()
	local ball = rivet_top.bobber

	if ball == nil then
		return
	end

	local rest: CFrame = ball.CFrame
	ball.CFrame = rest * CFrame.new(0, -0.6, 0)

	task.delay(0.4, rivet_thread("`after` at fishing.rivet:178", function()
		ball.CFrame = rest
	end, true))
end

remote_bobbed.OnClientEvent:Connect(rivet_thread("remote `bobbed`", bobbed, true))
rivet_top.WHITE = Color3.fromRGB(245, 240, 230)
rivet_top.INK = Color3.fromRGB(30, 24, 20)
rivet_top.BAR_BACK = Color3.fromRGB(40, 20, 20)
rivet_top.BAR = Color3.fromRGB(220, 60, 50)

function rivet_top.bit(name: string, shape, size: vector, color: Color3, at: CFrame)
	local _44 = Instance.new("Part")
	_44.Name = name
	_44.Shape = shape
	_44.Size = size
	_44.CFrame = at
	_44.Color = color
	_44.Material = Enum.Material.SmoothPlastic
	_44.Anchored = true
	_44.CanCollide = false
	_44.CanQuery = false
	_44.CanTouch = false
	return _44
end

function rivet_top.shroom(d: number, cap: Color3, beard: boolean)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model = Instance.new("Model")
	model.Name = "Look"

	do
		rivet_top.bit("Stem", Enum.PartType.Cylinder, Vector3.new(d * 0.55, d * 0.45, d * 0.45), rivet_top.WHITE, feet * CFrame.new(0, d * 0.28, 0) * CFrame.Angles(0, 0, math.rad(90))).Parent = model
		rivet_top.bit("Cap", Enum.PartType.Ball, Vector3.new(d, d * 0.6, d), cap, feet * CFrame.new(0, d * 0.65, 0)).Parent = model
		rivet_top.bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), rivet_top.INK, feet * CFrame.new(-d * 0.1, d * 0.34, -d * 0.22)).Parent = model
		rivet_top.bit("Eye", Enum.PartType.Ball, Vector3.new(d * 0.1, d * 0.14, d * 0.1), rivet_top.INK, feet * CFrame.new(d * 0.1, d * 0.34, -d * 0.22)).Parent = model

		do
			if beard then
				rivet_top.bit("Beard", Enum.PartType.Block, Vector3.new(d * 0.4, d * 0.25, d * 0.1), rivet_top.WHITE, feet * CFrame.new(0, d * 0.2, -d * 0.24)).Parent = model
			end
		end
	end

	return model
end

function rivet_top.chicken(d: number)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model_ = Instance.new("Model")
	model_.Name = "Look"

	do
		rivet_top.bit("Body", Enum.PartType.Ball, Vector3.new(d * 0.7, d * 0.6, d * 0.8), rivet_top.WHITE, feet * CFrame.new(0, d * 0.4, 0)).Parent = model_
		rivet_top.bit("Head", Enum.PartType.Ball, Vector3.new(d * 0.35, d * 0.35, d * 0.35), rivet_top.WHITE, feet * CFrame.new(0, d * 0.8, -d * 0.3)).Parent = model_
		rivet_top.bit("Comb", Enum.PartType.Block, Vector3.new(d * 0.06, d * 0.15, d * 0.2), Color3.fromRGB(220, 40, 40), feet * CFrame.new(0, d * 1, -d * 0.3)).Parent = model_
		rivet_top.bit("Beak", Enum.PartType.Block, Vector3.new(d * 0.1, d * 0.08, d * 0.15), Color3.fromRGB(240, 180, 40), feet * CFrame.new(0, d * 0.78, -d * 0.5)).Parent = model_
	end

	return model_
end

function rivet_top.dummy(d: number)
	local feet: CFrame = CFrame.new(0, -d / 2, 0)
	local model__ = Instance.new("Model")
	model__.Name = "Look"

	do
		rivet_top.bit("Post", Enum.PartType.Block, Vector3.new(d * 0.15, d * 0.8, d * 0.15), Color3.fromRGB(124, 86, 56), feet * CFrame.new(0, d * 0.4, 0)).Parent = model__
		rivet_top.bit("Arms", Enum.PartType.Block, Vector3.new(d * 0.7, d * 0.12, d * 0.12), Color3.fromRGB(124, 86, 56), feet * CFrame.new(0, d * 0.65, 0)).Parent = model__
		rivet_top.bit("Head", Enum.PartType.Ball, Vector3.new(d * 0.35, d * 0.35, d * 0.35), Color3.fromRGB(214, 190, 120), feet * CFrame.new(0, d * 0.95, 0)).Parent = model__
	end

	return model__
end

function rivet_top.look_of(foe)
	local d: number = foe.Size.X
	local _45 = rivet_Foe_kind(foe)

	if _45 == 0 then
		return rivet_top.shroom(d, Color3.fromRGB(235, 120, 110), false)
	elseif _45 == 1 then
		return rivet_top.shroom(d, Color3.fromRGB(200, 50, 45), false)
	elseif _45 == 2 then
		return rivet_top.shroom(d, Color3.fromRGB(140, 80, 50), true)
	elseif _45 == 3 then
		return rivet_top.chicken(d)
	else
		return rivet_top.dummy(d)
	end
end

do
	rivet_tag_signal("Foe", "Part", true):Connect(rivet_thread("`on` at looks.rivet:74", @native function(foe)
		local info: {any} = rivet_top.Kind_info(rivet_Foe_kind(foe))
		local look = rivet_top.look_of(foe)
		local parts: {any} = {}
		local rest: {any} = {}

		for _, child in look:GetChildren() do
			local part = child

			if not part:IsA("BasePart") then
				part = nil
			end

			if part == nil then
				continue
			end

			table.insert(parts, part)
			table.insert(rest, part.CFrame)
		end

		look.Parent = foe
		local billboardgui__ = Instance.new("BillboardGui")
		billboardgui__.Size = UDim2.new(0, 120, 0, 34)
		billboardgui__.StudsOffset = Vector3.new(0, foe.Size.Y * 0.8 + 1, 0)
		billboardgui__.MaxDistance = 80
		billboardgui__.Adornee = foe

		do
			do
				local _46 = Instance.new("TextLabel")
				_46.Size = UDim2.new(1, 0, 0, 20)
				_46.BackgroundTransparency = 1

				local function _47()
					if rivet_Foe_giant(foe) then
						_46.Text = `Lvl.{rivet_Foe_level(foe)} Giant {info.name}`
					else
						_46.Text = `Lvl.{rivet_Foe_level(foe)} {info.name}`
					end
				end

				rivet_follow(_46, _47, rivet_shows[31], rivet_shows[34])
				_46.TextColor3 = rivet_top.WHITE
				_46.TextStrokeTransparency = 0.3
				_46.Font = Enum.Font.SourceSansBold
				_46.TextScaled = true
				_46.Parent = billboardgui__
			end

			local frame = Instance.new("Frame")
			frame.Position = UDim2.new(0, 10, 0, 24)
			frame.Size = UDim2.new(1, -20, 0, 8)
			frame.BackgroundColor3 = rivet_top.BAR_BACK
			frame.BorderSizePixel = 0

			local function _48()
				local foe_health: number = rivet_Foe_health(foe)
				frame.Visible = foe_health < rivet_Foe_max_health(foe) and foe_health > 0
			end

			rivet_follow(frame, _48, rivet_shows[32], rivet_shows[33])

			do
				do
					local _49 = Instance.new("Frame")

					local function _50()
						_49.Size = UDim2.new(math.clamp(rivet_Foe_health(foe) / rivet_Foe_max_health(foe), 0, 1), 0, 1, 0)
					end

					rivet_follow(_49, _50, rivet_shows[32], rivet_shows[33])
					_49.BackgroundColor3 = rivet_top.BAR
					_49.BorderSizePixel = 0
					_49.Parent = frame
				end
			end

			frame.Parent = billboardgui__
		end

		billboardgui__.Parent = foe
		local clock: number = 0

		rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at looks.rivet:122", @native function(dt: number)
			clock += dt
			local foe_mood: number = rivet_Foe_mood(foe)
			local moving: boolean = foe_mood == 2 or foe_mood == 3
			local hop: number = if moving then math.abs(math.sin(clock * 10)) * foe.Size.Y * 0.08 else 0
			local squash: number = if foe_mood == 5 or foe_mood == 6 then 0.85 else 1
			local dead: boolean = foe_mood == 7
			local place: CFrame = foe.CFrame * CFrame.new(0, hop, 0)

			for i: number, part in parts do
				local at: CFrame = rest[i] or rivet_past_end(rest, i)
				local at_Position: vector = at.Position
				part.CFrame = place * CFrame.new(at_Position.X, at_Position.Y * squash, at_Position.Z) * at.Rotation

				if dead then
					part.Transparency = math.min(1, part.Transparency + dt)
				end
			end
		end, true)), foe)
	end, true))
end

do
	local function _51()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		rivet_live.spawned():Connect(rivet_thread("`on` at moves.rivet:62", function(player, character, life)
			if player ~= me then
				return
			end

			rivet_tie(rivet_child_sure(character, "Humanoid").StateChanged:Connect(rivet_thread("`on` at moves.rivet:67", function(_, now)
				if now == Enum.HumanoidStateType.Jumping then
					remote_jumped:FireServer()
				end
			end, true)), life)
		end, true))
	end

	_51()
end

function rivet_top.shelf()
	return {15, 23, 3, 4, 22, 38, 48, 46, 45, 44, 30, 31, 47, 35}
end

function rivet_top.price(item: number)
	return math.max(rivet_top.Item_info(item).buy, 1)
end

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

@native local function cast_seen(skill: number, at: vector, radius: number)
	local color: Color3

	if skill == 0 then
		color = Color3.fromRGB(120, 230, 120)
	else
		color = Color3.fromRGB(150, 110, 70)
	end

	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.4, 1, 1)
	ring.CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Color = color
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.3
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.Parent = workspace
	local clock: number = 0

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at skills.rivet:186", @native function(dt: number)
		clock += dt
		local wide: number = radius * 2 * math.min(clock / 0.25, 1)
		ring.Size = Vector3.new(0.4, wide, wide)
		ring.Transparency = math.lerp(0.3, 1, math.min(clock, 1))
	end, true)), ring)

	task.delay(1, rivet_thread("`after` at skills.rivet:193", function()
		ring:Destroy()
	end, true))
end

remote_cast_seen.OnClientEvent:Connect(rivet_thread("remote `cast_seen`", function(...)
	cast_seen(rivet_unpack.cast_seen(...))
end, true))

function rivet_top.icon_of(skill: number)
	if skill == 0 then
		return "rbxassetid://2528901754"
	else
		return "rbxassetid://3736598447"
	end
end

rivet_top.LIT = Color3.fromRGB(112, 241, 255)
rivet_top.SHREDS = Color3.fromRGB(167, 167, 167)

local function scroll_seen(reader, took: boolean)
	local root
	local it______________________________________ = rivet_as_kids(reader.Character, rivet_kids_Character, false)

	if it______________________________________ ~= nil then
		root = rivet_child_sure(it______________________________________, "HumanoidRootPart")
	else
		root = nil
	end

	if root == nil then
		return
	end

	local paper = Instance.new("Part")
	paper.Size = Vector3.new(0.2, 1.4, 1)
	paper.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
	paper.Color = if took then rivet_top.LIT else rivet_top.SHREDS
	paper.Material = Enum.Material.Neon
	paper.Transparency = 1
	paper.Anchored = true
	paper.CanCollide = false
	paper.CanQuery = false
	paper.Parent = workspace
	local clock: number = 0

	rivet_until(RunService.RenderStepped:Connect(rivet_thread("`on` at scrolls.rivet:94", @native function(dt: number)
		clock += dt
		local rise: number = math.min(clock / 0.3, 1)
		paper.CFrame = CFrame.new(root.Position + Vector3.new(0, 3 + 2 * rise, 0)) * CFrame.Angles(0, clock * 4, 0)
		paper.Transparency = if clock < 0.3 then 1 - rise else math.min((clock - 0.6) / 0.7, 1)
	end, true)), paper)

	task.delay(0.5, rivet_thread("`after` at scrolls.rivet:101", function()
		if took then
			local sparkles = Instance.new("ParticleEmitter")
			sparkles.Color = ColorSequence.new(rivet_top.LIT)
			sparkles.LightEmission = 1
			sparkles.Size = NumberSequence.new(0.3)
			sparkles.Speed = NumberRange.new(4, 8)
			sparkles.SpreadAngle = Vector2.new(180, 180)
			sparkles.Lifetime = NumberRange.new(0.5, 1)
			sparkles.Enabled = false
			sparkles.Parent = paper
			sparkles:Emit(30)
		else
			do
				local _52 = Instance.new("Explosion")
				_52.Position = paper.Position
				_52.BlastPressure = 0
				_52.DestroyJointRadiusPercent = 0
				_52.Parent = workspace
			end

			paper:Destroy()
		end
	end, true))

	task.delay(2, rivet_thread("`after` at scrolls.rivet:127", function()
		paper:Destroy()
	end, true))
end

remote_scroll_seen.OnClientEvent:Connect(rivet_thread("remote `scroll_seen`", scroll_seen, true))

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
	local _53 = rivet_tuple(2, string.match(text, "^(%d+)(.*)$")) or {text, ""}
	local whole: string, part: string = _53[1], _53[2]
	local sign: string = if n < 0 and string.match(text, "[1-9]") ~= nil then "-" else ""
	local fraction: string = if part == "" then "" else rivet_top.decimal_sign(language) .. string.sub(part, 2)
	return sign .. rivet_top.commas(whole, language) .. fraction
end

function rivet_top.language_of(player)
	return rivet_top.language_of_locale(player.LocaleId) or 13
end

function rivet_top.language_here()
	return rivet_top.language_of(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"))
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
rivet_top.LIT_ = Color3.fromRGB(112, 241, 255)
rivet_top.health = 0
rivet_top.max_health = 1
rivet_top.bag_open = false
rivet_top.stats_open = false
rivet_top.picked = nil
rivet_top.reading = nil
rivet_top.prompt = ""
rivet_top.prompt_place = 0
rivet_top.prompt_spot = nil
rivet_top.shop_open = false
rivet_top.craft_open = false

function rivet_top.bar(color: Color3, filled: number, text: string, y: number)
	local frame_ = Instance.new("Frame")
	frame_.Position = UDim2.new(0, 0, 0, y)
	frame_.Size = UDim2.new(1, 0, 0, 22)
	frame_.BackgroundColor3 = rivet_top.PANEL
	frame_.BorderSizePixel = 0

	do
		do
			local _54 = Instance.new("UICorner")
			_54.CornerRadius = UDim.new(0, 6)
			_54.Parent = frame_
		end

		local frame__ = Instance.new("Frame")
		frame__.Size = UDim2.new(math.clamp(filled, 0, 1), 0, 1, 0)
		frame__.BackgroundColor3 = color
		frame__.BorderSizePixel = 0

		do
			do
				local _55 = Instance.new("UICorner")
				_55.CornerRadius = UDim.new(0, 6)
				_55.Parent = frame__
			end
		end

		frame__.Parent = frame_

		do
			local _56 = Instance.new("TextLabel")
			_56.Size = UDim2.new(1, 0, 1, 0)
			_56.BackgroundTransparency = 1
			_56.Text = text
			_56.TextColor3 = rivet_top.LIGHT
			_56.TextStrokeTransparency = 0.5
			_56.Font = Enum.Font.SourceSansBold
			_56.TextScaled = true
			_56.Parent = frame_
		end
	end

	return frame_
end

function rivet_top.hud()
	local hero: {any} = Hero.record
	local vitals: {any} = Vitals.record
	local next_: number = rivet_top.exp_to_next_level(hero.level)
	local frame___ = Instance.new("Frame")
	frame___.AnchorPoint = Vector2.new(0, 1)
	frame___.Position = UDim2.new(0, 16, 1, -16)
	frame___.Size = UDim2.new(0, 300, 0, 110)
	frame___.BackgroundTransparency = 1

	do
		do
			local _57 = Instance.new("TextLabel")
			_57.Size = UDim2.new(0, 140, 0, 26)
			_57.BackgroundTransparency = 1

			local function _58()
				_57.Text = `Lvl.{hero.level}`
			end

			rivet_follow(_57, _58, rivet_shows[16])
			_57.TextColor3 = rivet_top.LIGHT
			_57.TextStrokeTransparency = 0.4
			_57.Font = Enum.Font.SourceSansBold
			_57.TextScaled = true
			_57.TextXAlignment = Enum.TextXAlignment.Left
			_57.Parent = frame___
		end

		do
			local _59 = Instance.new("TextLabel")
			_59.Position = UDim2.new(1, -140, 0, 0)
			_59.Size = UDim2.new(0, 140, 0, 26)
			_59.BackgroundTransparency = 1

			local function _60()
				_59.Text = rivet_top.grouped(hero.gold, 0, 13) .. " gold"
			end

			rivet_follow(_59, _60, rivet_shows[15])
			_59.TextColor3 = rivet_top.GOLD
			_59.TextStrokeTransparency = 0.4
			_59.Font = Enum.Font.SourceSansBold
			_59.TextScaled = true
			_59.TextXAlignment = Enum.TextXAlignment.Right
			_59.Parent = frame___
		end

		local _61 = rivet_top.health / rivet_top.max_health
		local _62 = math.floor(rivet_top.health)
		if _62 * 0 ~= 0 then rivet_whole("math.floor") end
		local _63 = _62
		local _64 = math.floor(rivet_top.max_health)
		if _64 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.bar(rivet_top.HEALTH, _61, `{_63} / {_64}`, 30).Parent = frame___
		local vitals_mana: number = vitals.mana
		local vitals_stats____: {any} = vitals.stats
		local vitals_stats_max_mana: number = vitals_stats____.max_mana
		local _65 = vitals_mana / vitals_stats_max_mana
		local _66 = math.floor(vitals_mana)
		if _66 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.bar(rivet_top.MANA, _65, `{_66} / {vitals_stats_max_mana}`, 56).Parent = frame___
		local hero_exp: number = hero.exp
		local _67 = hero_exp / next_
		local _68 = math.floor(hero_exp)
		if _68 * 0 ~= 0 then rivet_whole("math.floor") end
		local _69 = _68
		local _70 = math.floor(next_)
		if _70 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.bar(rivet_top.EXP, _67, `{_69} / {_70} exp`, 82).Parent = frame___
	end

	return frame___
end

function rivet_top.stack_text(stack: {any})
	local stack_count____: number = stack.count
	return if stack_count____ > 1 then `{stack_count____}` else ""
end

function rivet_top.stars(stack: {any})
	local took: number = #stack.scrolls

	if took == 0 then
		return ""
	elseif took == 1 then
		return "★"
	elseif took == 2 then
		return "★★"
	elseif took == 3 then
		return "★★★"
	else
		return `★{took}`
	end
end

function rivet_top.cell(stack: {any}, place: number)
	local info: {any} = rivet_top.Item_info(stack.item)
	local button = Instance.new("ImageButton")
	button.Size = UDim2.new(0, 52, 0, 52)

	local function _71()
		if rivet_top.picked == place then
			button.BackgroundColor3 = rivet_top.EDGE
		else
			button.BackgroundColor3 = rivet_top.PANEL
		end
	end

	rivet_follow(button, _71, rivet_shows[4])
	button.Image = info.icon

	do
		do
			local _72 = Instance.new("UICorner")
			_72.CornerRadius = UDim.new(0, 6)
			_72.Parent = button
		end

		do
			local _73 = Instance.new("TextLabel")
			_73.AnchorPoint = Vector2.new(1, 1)
			_73.Position = UDim2.new(1, -3, 1, -1)
			_73.Size = UDim2.new(0, 30, 0, 18)
			_73.BackgroundTransparency = 1

			local function _74()
				_73.Text = rivet_top.stack_text(stack)
			end

			rivet_follow(_73, _74, rivet_shows[9])
			_73.TextColor3 = rivet_top.LIGHT
			_73.TextStrokeTransparency = 0.3
			_73.Font = Enum.Font.SourceSansBold
			_73.TextScaled = true
			_73.TextXAlignment = Enum.TextXAlignment.Right
			_73.Parent = button
		end

		do
			local _75 = Instance.new("TextLabel")
			_75.Position = UDim2.new(0, 3, 0, 1)
			_75.Size = UDim2.new(0, 40, 0, 14)
			_75.BackgroundTransparency = 1

			local function _76()
				_75.Text = rivet_top.stars(stack)
			end

			rivet_follow(_75, _76, rivet_shows[12], rivet_shows[26])
			_75.TextColor3 = rivet_top.LIT_
			_75.TextStrokeTransparency = 0.3
			_75.Font = Enum.Font.SourceSansBold
			_75.TextScaled = true
			_75.TextXAlignment = Enum.TextXAlignment.Left
			_75.Parent = button
		end
	end

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:172", function()
		if rivet_top.reading ~= nil then
			rivet_top.chosen({"Bag", place})
			return
		end

		rivet_top.picked = if rivet_top.picked == place then nil else place
		rivet_show(rivet_shows[4])
	end))

	return button
end

function rivet_top.worn(slot: number)
	local piece: {any}? = Hero.record.gear[slot]
	local name: string = if piece ~= nil then rivet_top.Stack_title(piece) .. " " .. rivet_top.stars(piece) else "nothing"
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 26)
	button.BackgroundColor3 = rivet_top.PANEL
	button.Text = rivet_top.rivet_show_Slot(slot) .. ": " .. name
	button.TextColor3 = if piece == nil then rivet_top.DIM else rivet_top.LIGHT
	button.Font = Enum.Font.SourceSans
	button.TextScaled = true
	button.TextXAlignment = Enum.TextXAlignment.Left

	button.Activated:Connect(rivet_thread("`on` at screen.rivet:198", function()
		if rivet_top.reading ~= nil then
			rivet_top.chosen({"Worn", slot})
		elseif piece ~= nil then
			local _77 = buffer.create(1)
			buffer.writeu8(_77, 0, slot)
			remote_unequip:FireServer(_77)
		end
	end))

	return button
end

function rivet_top.chosen(spot: {any})
	local place: number = rivet_top.reading

	if place == nil then
		return
	end

	rivet_top.reading = nil
	rivet_show(rivet_shows[5])

	if place > #Hero.record.bag then
		return
	end

	local _78 = Hero.record.bag
	local effect: {any} = rivet_top.Item_info((_78[place] or rivet_past_end(_78, place)).item).effect

	if effect == nil then
		return
	end

	if rivet_top.Effect_scroll(effect) then
		rivet_ask(remote_read_scroll, "read_scroll", rivet_pack.read_scroll(place, spot))
		return
	end

	rivet_top.prompt_place = place
	rivet_top.prompt_spot = spot
	rivet_top.prompt = if effect == Effect_Rename then "Name your item..." else "Write your item's lore..."
	rivet_show(rivet_shows[6])
end

function rivet_top.prompt_window()
	local frame____ = Instance.new("Frame")
	frame____.AnchorPoint = Vector2.new(0.5, 0)
	frame____.Position = UDim2.new(0.5, 0, 0, 110)
	frame____.Size = UDim2.new(0, 380, 0, 96)
	frame____.BackgroundColor3 = rivet_top.PANEL
	frame____.BackgroundTransparency = 0.1

	local function _79()
		frame____.Visible = rivet_top.prompt ~= ""
	end

	rivet_follow(frame____, _79, rivet_shows[6])

	do
		local _80 = Instance.new("UICorner")
		_80.CornerRadius = UDim.new(0, 8)
		_80.Parent = frame____
	end

	local box = Instance.new("TextBox")
	box.Position = UDim2.new(0, 10, 0, 8)
	box.Size = UDim2.new(1, -20, 0, 40)
	box.BackgroundColor3 = Color3.fromRGB(24, 20, 30)

	local function _81()
		box.PlaceholderText = rivet_top.prompt
	end

	rivet_follow(box, _81, rivet_shows[6])
	box.Text = ""
	box.TextColor3 = rivet_top.LIGHT
	box.PlaceholderColor3 = rivet_top.DIM
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.SourceSans
	box.TextScaled = true

	do
		do
			local _82 = Instance.new("UICorner")
			_82.CornerRadius = UDim.new(0, 6)
			_82.Parent = box
		end
	end

	box.Parent = frame____
	local send = rivet_top.small_button("Send", 0.1, 120)
	send.Parent = frame____
	local cancel = rivet_top.small_button("Cancel", 0.55, 120)
	cancel.Parent = frame____

	send.Activated:Connect(rivet_thread("`on` at screen.rivet:260", function()
		local text: string = box.Text
		local spot: {any}? = rivet_top.prompt_spot
		rivet_top.prompt = ""
		rivet_show(rivet_shows[6])
		box.Text = ""
		local piece: {any}? = spot

		if piece ~= nil then
			rivet_ask(remote_write_on, "write_on", rivet_pack.write_on(rivet_top.prompt_place, piece, text))
		else
			rivet_ask(remote_shout, "shout", rivet_pack.shout(rivet_top.prompt_place, text))
		end
	end))

	cancel.Activated:Connect(rivet_thread("`on` at screen.rivet:273", function()
		rivet_top.prompt = ""
		rivet_show(rivet_shows[6])
		box.Text = ""
	end, true))

	return frame____
end

function rivet_top.picked_stack()
	local place: number = rivet_top.picked

	if place == nil then
		return nil
	end

	if place > #Hero.record.bag then
		return nil
	end

	local _83 = Hero.record.bag
	return _83[place] or rivet_past_end(_83, place)
end

function rivet_top.about_text()
	if rivet_top.reading ~= nil then
		return "Pick a piece of gear for it"
	end

	local stack: {any} = rivet_top.picked_stack()

	if stack == nil then
		return ""
	end

	local about: string = rivet_top.Item_info(stack.item).about
	local stack_story: string = stack.story
	return if stack_story ~= "" then rivet_top.Stack_title(stack) .. ": \"" .. stack_story .. "\"" else about
end

function rivet_top.action_text(stack: {any}?)
	local info: {any} = if stack ~= nil then rivet_top.Item_info(stack.item) else nil

	if info == nil then
		return ""
	end

	if info.slot ~= nil then
		return "Wear"
	else
		local info_effect: {any}? = info.effect
		local _84 = if info_effect ~= nil then rivet_top.Effect_scroll(info_effect) else nil

		if _84 == nil then
			_84 = false
		end

		if _84 then
			return "Read"
		elseif info_effect == Effect_Rename or info_effect == Effect_Lore then
			return "Write"
		elseif info_effect == Effect_Megaphone then
			return "Shout"
		else
			local _85 = if info_effect ~= nil then rivet_top.Effect_usable(info_effect) else nil

			if _85 == nil then
				_85 = false
			end

			if _85 then
				return "Use"
			else
				return ""
			end
		end
	end
end

function rivet_top.drop_text(stack: {any}?)
	local held_: {any} = stack

	if held_ == nil then
		return ""
	end

	return if Dealing.record.with_name ~= "" then "Offer" else if rivet_top.shop_open then "Sell for " .. rivet_top.grouped(rivet_top.Item_info(held_.item).sell * held_.count, 0, 13) else "Drop"
end

function rivet_top.bag_window()
	local frame_____ = Instance.new("Frame")
	frame_____.AnchorPoint = Vector2.new(1, 0.5)
	frame_____.Position = UDim2.new(1, -16, 0.5, 0)
	frame_____.Size = UDim2.new(0, 380, 0, 520)
	frame_____.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_____.BackgroundTransparency = 0.1

	local function _86()
		frame_____.Visible = rivet_top.bag_open
	end

	rivet_follow(frame_____, _86, rivet_shows[2])

	do
		local _87 = Instance.new("UICorner")
		_87.CornerRadius = UDim.new(0, 10)
		_87.Parent = frame_____
	end

	do
		local _88 = Instance.new("UIPadding")
		_88.PaddingTop = UDim.new(0, 10)
		_88.PaddingLeft = UDim.new(0, 10)
		_88.PaddingRight = UDim.new(0, 10)
		_88.Parent = frame_____
	end

	do
		local _89 = Instance.new("TextLabel")
		_89.Size = UDim2.new(1, 0, 0, 26)
		_89.BackgroundTransparency = 1

		local function _90()
			_89.Text = `Bag  {#Hero.record.bag} / {40}`
		end

		rivet_follow(_89, _90, rivet_shows[14], rivet_shows[27])
		_89.TextColor3 = rivet_top.LIGHT
		_89.Font = Enum.Font.SourceSansBold
		_89.TextScaled = true
		_89.Parent = frame_____
	end

	local frame______ = Instance.new("Frame")
	frame______.Position = UDim2.new(0, 0, 0, 32)
	frame______.Size = UDim2.new(1, 0, 0, 180)
	frame______.BackgroundTransparency = 1

	do
		do
			local _91 = Instance.new("UIListLayout")
			_91.Padding = UDim.new(0, 2)
			_91.Parent = frame______
		end

		do
			for slot: number = 0, 5 do
				rivet_top.worn(slot).Parent = frame______
			end
		end
	end

	frame______.Parent = frame_____
	local scrollingframe = Instance.new("ScrollingFrame")
	scrollingframe.Position = UDim2.new(0, 0, 0, 220)
	scrollingframe.Size = UDim2.new(1, 0, 0, 220)
	scrollingframe.BackgroundTransparency = 1
	scrollingframe.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _92 = Instance.new("UIGridLayout")
			_92.CellSize = UDim2.new(0, 52, 0, 52)
			_92.CellPadding = UDim2.new(0, 6, 0, 6)
			_92.Parent = scrollingframe
		end

		@native local function _93()
			for place: number, stack: {any} in Hero.record.bag do
				rivet_top.cell(stack, place).Parent = scrollingframe
			end
		end

		rivet_remake(scrollingframe, _93, rivet_shows[14])
	end

	scrollingframe.Parent = frame_____

	do
		local _94 = Instance.new("TextLabel")
		_94.Position = UDim2.new(0, 0, 0, 446)
		_94.Size = UDim2.new(1, 0, 0, 22)
		_94.BackgroundTransparency = 1

		local function _95()
			_94.Text = rivet_top.about_text()
		end

		rivet_follow(_94, _95, rivet_shows[4], rivet_shows[5], rivet_shows[10], rivet_shows[11], rivet_shows[13], rivet_shows[14], rivet_shows[27])
		_94.TextColor3 = rivet_top.DIM
		_94.Font = Enum.Font.SourceSans
		_94.TextScaled = true
		_94.Parent = frame_____
	end

	local act = Instance.new("TextButton")
	act.Position = UDim2.new(0, 0, 0, 474)
	act.Size = UDim2.new(0.48, 0, 0, 34)
	act.BackgroundColor3 = rivet_top.EDGE

	local function _96()
		act.Text = rivet_top.action_text(rivet_top.picked_stack())
	end

	rivet_follow(act, _96, rivet_shows[4], rivet_shows[10], rivet_shows[14], rivet_shows[27])
	act.TextColor3 = rivet_top.LIGHT
	act.Font = Enum.Font.SourceSansBold
	act.TextScaled = true

	local function _97()
		act.Visible = rivet_top.action_text(rivet_top.picked_stack()) ~= ""
	end

	rivet_follow(act, _97, rivet_shows[4], rivet_shows[10], rivet_shows[14], rivet_shows[27])
	act.Parent = frame_____
	local drop = Instance.new("TextButton")
	drop.Position = UDim2.new(0.52, 0, 0, 474)
	drop.Size = UDim2.new(0.48, 0, 0, 34)
	drop.BackgroundColor3 = rivet_top.EDGE

	local function _98()
		drop.Text = rivet_top.drop_text(rivet_top.picked_stack())
	end

	rivet_follow(drop, _98, rivet_shows[4], rivet_shows[7], rivet_shows[9], rivet_shows[10], rivet_shows[14], rivet_shows[25], rivet_shows[27])
	drop.TextColor3 = rivet_top.LIGHT
	drop.Font = Enum.Font.SourceSansBold
	drop.TextScaled = true

	local function _99()
		drop.Visible = rivet_top.picked_stack() ~= nil
	end

	rivet_follow(drop, _99, rivet_shows[4], rivet_shows[14], rivet_shows[27])
	drop.Parent = frame_____

	act.Activated:Connect(rivet_thread("`on` at screen.rivet:406", function()
		local place: number = rivet_top.picked

		if place == nil then
			return
		end

		local info: {any}
		local it__________________________________________: {any}? = rivet_top.picked_stack()

		if it__________________________________________ ~= nil then
			info = rivet_top.Item_info(it__________________________________________.item)
		else
			info = nil
		end

		if info == nil then
			return
		end

		if info.slot ~= nil then
			remote_equip:FireServer(rivet_pack.equip(place))
			rivet_top.picked = nil
			rivet_show(rivet_shows[4])
		else
			local info_effect_: {any}? = info.effect

			if info_effect_ == Effect_Megaphone then
				rivet_top.prompt_place = place
				rivet_top.prompt_spot = nil
				rivet_top.prompt = "Enter shout message..."
				rivet_top.picked = nil
				rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[6])
			else
				local _100 = if info_effect_ ~= nil then rivet_top.Effect_scroll(info_effect_) else nil

				if _100 == nil then
					_100 = false
				end

				if _100 or info_effect_ == Effect_Rename or info_effect_ == Effect_Lore then
					rivet_top.reading = place
					rivet_top.picked = nil
					rivet_show_sets(nil, nil, rivet_shows[4], rivet_shows[5])
				else
					remote_use_item:FireServer(rivet_pack.use_item(place))
				end
			end
		end
	end, true))

	drop.Activated:Connect(rivet_thread("`on` at screen.rivet:426", function()
		local place: number = rivet_top.picked

		if place == nil then
			return
		end

		local stack: {any} = rivet_top.picked_stack()

		if stack == nil then
			return
		end

		rivet_top.picked = nil
		rivet_show(rivet_shows[4])

		if Dealing.record.with_name ~= "" then
			rivet_top.remote_put_up:FireServer(rivet_pack.put_up(place, stack.count))
		elseif rivet_top.shop_open then
			rivet_ask(remote_sell, "sell", rivet_pack.sell(place, stack.count))
		else
			remote_drop_item:FireServer(rivet_pack.drop_item(place))
		end
	end))

	return frame_____
end

function rivet_top.stat_row(stat: number, name: string)
	local frame_______ = Instance.new("Frame")
	frame_______.Size = UDim2.new(1, 0, 0, 30)
	frame_______.BackgroundTransparency = 1

	do
		local _101 = Instance.new("TextLabel")
		_101.Size = UDim2.new(1, -40, 1, 0)
		_101.BackgroundTransparency = 1

		local function _102()
			_101.Text = `{name}  {Hero.record.points[stat] or 0}`
		end

		rivet_follow(_101, _102, rivet_shows[17], rivet_shows[29])
		_101.TextColor3 = rivet_top.LIGHT
		_101.Font = Enum.Font.SourceSansBold
		_101.TextScaled = true
		_101.TextXAlignment = Enum.TextXAlignment.Left
		_101.Parent = frame_______
	end

	local plus = Instance.new("TextButton")
	plus.Position = UDim2.new(1, -34, 0, 0)
	plus.Size = UDim2.new(0, 34, 1, 0)
	plus.BackgroundColor3 = rivet_top.EDGE
	plus.Text = "+"
	plus.TextColor3 = rivet_top.LIGHT
	plus.Font = Enum.Font.SourceSansBold
	plus.TextScaled = true

	local function _103()
		plus.Visible = rivet_top.Hero_points_left(Hero.record) > 0
	end

	rivet_follow(plus, _103, rivet_shows[16], rivet_shows[17], rivet_shows[29])
	plus.Parent = frame_______

	plus.Activated:Connect(rivet_thread("`on` at screen.rivet:465", function()
		local _104 = buffer.create(1)
		buffer.writeu8(_104, 0, stat)
		remote_raise:FireServer(_104)
	end, true))

	return frame_______
end

function rivet_top.line(text: string)
	local _105 = Instance.new("TextLabel")
	_105.Size = UDim2.new(1, 0, 0, 22)
	_105.BackgroundTransparency = 1
	_105.Text = text
	_105.TextColor3 = rivet_top.DIM
	_105.Font = Enum.Font.SourceSans
	_105.TextScaled = true
	_105.TextXAlignment = Enum.TextXAlignment.Left
	return _105
end

function rivet_top.stats_window()
	local stats: {any} = Vitals.record.stats
	local frame________ = Instance.new("Frame")
	frame________.AnchorPoint = Vector2.new(0, 0.5)
	frame________.Position = UDim2.new(0, 16, 0.5, -40)
	frame________.Size = UDim2.new(0, 260, 0, 420)
	frame________.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame________.BackgroundTransparency = 0.1

	local function _106()
		frame________.Visible = rivet_top.stats_open
	end

	rivet_follow(frame________, _106, rivet_shows[3])

	do
		do
			local _107 = Instance.new("UICorner")
			_107.CornerRadius = UDim.new(0, 10)
			_107.Parent = frame________
		end

		do
			local _108 = Instance.new("UIPadding")
			_108.PaddingTop = UDim.new(0, 10)
			_108.PaddingLeft = UDim.new(0, 12)
			_108.PaddingRight = UDim.new(0, 12)
			_108.Parent = frame________
		end

		do
			local _109 = Instance.new("UIListLayout")
			_109.Padding = UDim.new(0, 4)
			_109.Parent = frame________
		end

		do
			local _110 = Instance.new("TextLabel")
			_110.Size = UDim2.new(1, 0, 0, 26)
			_110.BackgroundTransparency = 1

			local function _111()
				_110.Text = `{rivet_top.Hero_points_left(Hero.record)} points left`
			end

			rivet_follow(_110, _111, rivet_shows[16], rivet_shows[17], rivet_shows[29])
			_110.TextColor3 = rivet_top.GOLD
			_110.Font = Enum.Font.SourceSansBold
			_110.TextScaled = true
			_110.Parent = frame________
		end

		rivet_top.stat_row(0, "STR").Parent = frame________
		rivet_top.stat_row(2, "DEX").Parent = frame________
		rivet_top.stat_row(1, "INT").Parent = frame________
		rivet_top.stat_row(3, "VIT").Parent = frame________
		rivet_top.line(`Damage {stats.damage}`).Parent = frame________
		rivet_top.line(`Defense {stats.defense}`).Parent = frame________
		rivet_top.line(`Health {stats.max_health}`).Parent = frame________
		rivet_top.line(`Mana {stats.max_mana}`).Parent = frame________
		local _112 = math.floor(stats.critical_chance * 1000)
		if _112 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.line(`Critical {_112 / 10}%`).Parent = frame________
		local _113 = math.floor(stats.block_chance * 1000)
		if _113 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.line(`Block {_113 / 10}%`).Parent = frame________
		local _114 = math.floor(stats.attack_speed * 100)
		if _114 * 0 ~= 0 then rivet_whole("math.floor") end
		rivet_top.line(`Attack speed {_114 / 100}`).Parent = frame________
	end

	return frame________
end

function rivet_top.stamina_bar()
	local vitals: {any} = Vitals.record
	local most: number = vitals.stats.stamina
	local frame_________ = Instance.new("Frame")
	frame_________.AnchorPoint = Vector2.new(0, 0.5)
	frame_________.Position = UDim2.new(0.5, 60, 0.5, 0)
	frame_________.Size = UDim2.new(0, 10, 0, most * 10)
	frame_________.BackgroundColor3 = rivet_top.PANEL

	local function _115()
		if vitals.tired then
			frame_________.BorderSizePixel = 2
		else
			frame_________.BorderSizePixel = 0
		end
	end

	rivet_follow(frame_________, _115, rivet_shows[20])
	frame_________.BorderColor3 = rivet_top.TIRED

	local function _116()
		frame_________.Visible = vitals.stamina < most
	end

	rivet_follow(frame_________, _116, rivet_shows[19])

	do
		do
			local _117 = Instance.new("Frame")
			_117.AnchorPoint = Vector2.new(0, 1)
			_117.Position = UDim2.new(0, 0, 1, 0)

			local function _118()
				_117.Size = UDim2.new(1, 0, math.clamp(vitals.stamina / most, 0, 1), 0)
			end

			rivet_follow(_117, _118, rivet_shows[19])
			_117.BackgroundColor3 = rivet_top.STAMINA
			_117.BorderSizePixel = 0
			_117.Parent = frame_________
		end
	end

	return frame_________
end

function rivet_top.skill_button(skill: number, action)
	local info: {any} = rivet_top.Skill_info(skill)
	local cooling: boolean = Casting.record.cooling[skill] ~= nil
	local short_: boolean = Vitals.record.mana < info.mana
	local frame__________ = Instance.new("Frame")
	frame__________.Size = UDim2.new(0, 64, 0, 64)
	frame__________.BackgroundColor3 = rivet_top.PANEL
	frame__________.BorderSizePixel = 0

	do
		do
			local _119 = Instance.new("UICorner")
			_119.CornerRadius = UDim.new(0, 8)
			_119.Parent = frame__________
		end

		do
			local _120 = Instance.new("ImageLabel")
			_120.Size = UDim2.new(1, 0, 1, 0)
			_120.BackgroundTransparency = 1
			_120.Image = rivet_top.icon_of(skill)
			_120.ImageTransparency = if cooling or short_ then 0.6 else 0
			_120.Parent = frame__________
		end

		do
			local _121 = Instance.new("InputActionLabel")
			_121.AnchorPoint = Vector2.new(0, 0)
			_121.Position = UDim2.new(0, 2, 0, 2)
			_121.Size = UDim2.new(0, 20, 0, 20)
			_121.InputAction = action
			_121.Parent = frame__________
		end

		do
			local _122 = Instance.new("TextLabel")
			_122.AnchorPoint = Vector2.new(0.5, 0)
			_122.Position = UDim2.new(0.5, 0, 1, 2)
			_122.Size = UDim2.new(1, 20, 0, 16)
			_122.BackgroundTransparency = 1
			_122.Text = `{info.name}  {info.mana} MP`
			_122.TextColor3 = if short_ then rivet_top.HEALTH else rivet_top.DIM
			_122.TextStrokeTransparency = 0.5
			_122.Font = Enum.Font.SourceSans
			_122.TextScaled = true
			_122.Parent = frame__________
		end
	end

	return frame__________
end

function rivet_top.skill_bar()
	local frame___________ = Instance.new("Frame")
	frame___________.AnchorPoint = Vector2.new(0.5, 1)
	frame___________.Position = UDim2.new(0.5, 0, 1, -30)
	frame___________.Size = UDim2.new(0, 140, 0, 64)
	frame___________.BackgroundTransparency = 1

	do
		do
			local _123 = Instance.new("UIListLayout")
			_123.FillDirection = Enum.FillDirection.Horizontal
			_123.Padding = UDim.new(0, 12)
			_123.Parent = frame___________
		end

		rivet_top.skill_button(0, input_Cast_actions.regenerate).Parent = frame___________
		rivet_top.skill_button(1, input_Cast_actions.slam).Parent = frame___________
	end

	return frame___________
end

function rivet_top.ware(item: number)
	local info: {any} = rivet_top.Item_info(item)
	local cost: number = rivet_top.price(item)
	local frame____________ = Instance.new("Frame")
	frame____________.Size = UDim2.new(1, 0, 0, 44)
	frame____________.BackgroundColor3 = rivet_top.PANEL
	frame____________.BorderSizePixel = 0

	do
		local _124 = Instance.new("UICorner")
		_124.CornerRadius = UDim.new(0, 6)
		_124.Parent = frame____________
	end

	do
		local _125 = Instance.new("ImageLabel")
		_125.Size = UDim2.new(0, 44, 0, 44)
		_125.BackgroundTransparency = 1
		_125.Image = info.icon
		_125.Parent = frame____________
	end

	do
		local _126 = Instance.new("TextLabel")
		_126.Position = UDim2.new(0, 52, 0, 2)
		_126.Size = UDim2.new(1, -140, 0, 22)
		_126.BackgroundTransparency = 1
		_126.Text = info.name
		_126.TextColor3 = rivet_top.LIGHT
		_126.Font = Enum.Font.SourceSansBold
		_126.TextScaled = true
		_126.TextXAlignment = Enum.TextXAlignment.Left
		_126.Parent = frame____________
	end

	do
		local _127 = Instance.new("TextLabel")
		_127.Position = UDim2.new(0, 52, 0, 24)
		_127.Size = UDim2.new(1, -140, 0, 18)
		_127.BackgroundTransparency = 1
		_127.Text = rivet_top.grouped(cost, 0, 13) .. " gold"

		local function _128()
			if Hero.record.gold >= cost then
				_127.TextColor3 = rivet_top.GOLD
			else
				_127.TextColor3 = rivet_top.DIM
			end
		end

		rivet_follow(_127, _128, rivet_shows[15])
		_127.Font = Enum.Font.SourceSans
		_127.TextScaled = true
		_127.TextXAlignment = Enum.TextXAlignment.Left
		_127.Parent = frame____________
	end

	local buying = Instance.new("TextButton")
	buying.AnchorPoint = Vector2.new(1, 0.5)
	buying.Position = UDim2.new(1, -6, 0.5, 0)
	buying.Size = UDim2.new(0, 76, 0, 32)
	buying.BackgroundColor3 = rivet_top.EDGE
	buying.Text = "Buy"
	buying.TextColor3 = rivet_top.LIGHT
	buying.Font = Enum.Font.SourceSansBold
	buying.TextScaled = true

	do
		do
			local _129 = Instance.new("UICorner")
			_129.CornerRadius = UDim.new(0, 6)
			_129.Parent = buying
		end
	end

	buying.Parent = frame____________

	buying.Activated:Connect(rivet_thread("`on` at screen.rivet:641", function()
		rivet_ask(remote_buy, "buy", rivet_pack.buy(item, 1))
	end))

	return frame____________
end

function rivet_top.shop_window()
	local frame_____________ = Instance.new("Frame")
	frame_____________.AnchorPoint = Vector2.new(0, 0.5)
	frame_____________.Position = UDim2.new(0, 16, 0.5, -40)
	frame_____________.Size = UDim2.new(0, 320, 0, 460)
	frame_____________.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_____________.BackgroundTransparency = 0.1

	local function _130()
		frame_____________.Visible = rivet_top.shop_open
	end

	rivet_follow(frame_____________, _130, rivet_shows[7])

	do
		local _131 = Instance.new("UICorner")
		_131.CornerRadius = UDim.new(0, 10)
		_131.Parent = frame_____________
	end

	do
		local _132 = Instance.new("UIPadding")
		_132.PaddingTop = UDim.new(0, 10)
		_132.PaddingLeft = UDim.new(0, 10)
		_132.PaddingRight = UDim.new(0, 10)
		_132.Parent = frame_____________
	end

	do
		local _133 = Instance.new("TextLabel")
		_133.Size = UDim2.new(1, -40, 0, 26)
		_133.BackgroundTransparency = 1
		_133.Text = "Shop"
		_133.TextColor3 = rivet_top.LIGHT
		_133.Font = Enum.Font.SourceSansBold
		_133.TextScaled = true
		_133.TextXAlignment = Enum.TextXAlignment.Left
		_133.Parent = frame_____________
	end

	local close_ = Instance.new("TextButton")
	close_.AnchorPoint = Vector2.new(1, 0)
	close_.Position = UDim2.new(1, 0, 0, 0)
	close_.Size = UDim2.new(0, 30, 0, 26)
	close_.BackgroundColor3 = rivet_top.EDGE
	close_.Text = "X"
	close_.TextColor3 = rivet_top.LIGHT
	close_.Font = Enum.Font.SourceSansBold
	close_.TextScaled = true
	close_.Parent = frame_____________

	close_.Activated:Connect(rivet_thread("`on` at screen.rivet:680", function()
		rivet_top.shop_open = false
		rivet_show(rivet_shows[7])
	end, true))

	local scrollingframe_ = Instance.new("ScrollingFrame")
	scrollingframe_.Position = UDim2.new(0, 0, 0, 34)
	scrollingframe_.Size = UDim2.new(1, 0, 1, -44)
	scrollingframe_.BackgroundTransparency = 1
	scrollingframe_.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe_.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _134 = Instance.new("UIListLayout")
			_134.Padding = UDim.new(0, 4)
			_134.Parent = scrollingframe_
		end

		do
			for _, item: number in rivet_top.shelf() do
				rivet_top.ware(item).Parent = scrollingframe_
			end
		end
	end

	scrollingframe_.Parent = frame_____________
	return frame_____________
end

function rivet_top.small_button(text: string, x: number, width: number)
	local textbutton = Instance.new("TextButton")
	textbutton.Position = UDim2.new(x, 0, 1, -34)
	textbutton.Size = UDim2.new(0, width, 0, 30)
	textbutton.BackgroundColor3 = rivet_top.EDGE
	textbutton.Text = text
	textbutton.TextColor3 = rivet_top.LIGHT
	textbutton.Font = Enum.Font.SourceSansBold
	textbutton.TextScaled = true

	do
		do
			local _135 = Instance.new("UICorner")
			_135.CornerRadius = UDim.new(0, 6)
			_135.Parent = textbutton
		end
	end

	return textbutton
end

function rivet_top.asking(text: string, shown: boolean, yes, no)
	local frame______________ = Instance.new("Frame")
	frame______________.AnchorPoint = Vector2.new(0.5, 0)
	frame______________.Position = UDim2.new(0.5, 0, 0, 110)
	frame______________.Size = UDim2.new(0, 360, 0, 84)
	frame______________.BackgroundColor3 = rivet_top.PANEL
	frame______________.BackgroundTransparency = 0.1
	frame______________.Visible = shown

	do
		local _136 = Instance.new("UICorner")
		_136.CornerRadius = UDim.new(0, 8)
		_136.Parent = frame______________
	end

	do
		local _137 = Instance.new("TextLabel")
		_137.Position = UDim2.new(0, 10, 0, 6)
		_137.Size = UDim2.new(1, -20, 0, 34)
		_137.BackgroundTransparency = 1
		_137.Text = text
		_137.TextColor3 = rivet_top.LIGHT
		_137.Font = Enum.Font.SourceSansBold
		_137.TextScaled = true
		_137.Parent = frame______________
	end

	local accept = rivet_top.small_button("Accept", 0.1, 120)
	accept.Parent = frame______________
	local decline = rivet_top.small_button("Decline", 0.55, 120)
	decline.Parent = frame______________

	accept.Activated:Connect(rivet_thread("`on` at screen.rivet:739", function()
		yes()
	end, true))

	decline.Activated:Connect(rivet_thread("`on` at screen.rivet:743", function()
		no()
	end, true))

	return frame______________
end

function rivet_top.member_row(name: string, id: number, leader: number)
	local me: number
	local it____________________________________________ = Players.LocalPlayer

	if it____________________________________________ ~= nil then
		me = it____________________________________________.UserId
	else
		me = nil
	end

	if me == nil then
		me = 0
	end

	local frame_______________ = Instance.new("Frame")
	frame_______________.Size = UDim2.new(1, 0, 0, 24)
	frame_______________.BackgroundTransparency = 1

	do
		local _138 = Instance.new("TextLabel")
		_138.Size = UDim2.new(1, -30, 1, 0)
		_138.BackgroundTransparency = 1
		_138.Text = if id == leader then name .. " (leader)" else name
		_138.TextColor3 = if id == me then rivet_top.GOLD else rivet_top.LIGHT
		_138.TextStrokeTransparency = 0.5
		_138.Font = Enum.Font.SourceSansBold
		_138.TextScaled = true
		_138.TextXAlignment = Enum.TextXAlignment.Left
		_138.Parent = frame_______________
	end

	local out = Instance.new("TextButton")
	out.Position = UDim2.new(1, -26, 0, 0)
	out.Size = UDim2.new(0, 26, 1, 0)
	out.BackgroundColor3 = rivet_top.EDGE
	out.Text = "x"
	out.TextColor3 = rivet_top.LIGHT
	out.Font = Enum.Font.SourceSansBold
	out.TextScaled = true
	out.Visible = leader == me and id ~= me
	out.Parent = frame_______________

	out.Activated:Connect(rivet_thread("`on` at screen.rivet:775", function()
		local _140 = rivet_playing()
		local _141 = nil

		for _, one in _140 do
			if one.UserId == id then
				_141 = one
				break
			end
		end

		local _139 = _141

		if _139 == nil then
			return
		end

		remote_kick:FireServer(_139)
	end, true))

	return frame_______________
end

function rivet_top.party_window()
	local partying: {any} = Partying.record
	local members: {any} = partying.names
	local frame________________ = Instance.new("Frame")
	frame________________.Position = UDim2.new(0, 16, 0, 80)

	local function _142()
		frame________________.Size = UDim2.new(0, 200, 0, 40 + #members * 26)
	end

	rivet_follow(frame________________, _142, rivet_shows[28])
	frame________________.BackgroundColor3 = rivet_top.PANEL
	frame________________.BackgroundTransparency = 0.3

	local function _143()
		frame________________.Visible = #members > 0
	end

	rivet_follow(frame________________, _143, rivet_shows[28])

	do
		local _144 = Instance.new("UICorner")
		_144.CornerRadius = UDim.new(0, 8)
		_144.Parent = frame________________
	end

	do
		local _145 = Instance.new("UIPadding")
		_145.PaddingTop = UDim.new(0, 6)
		_145.PaddingLeft = UDim.new(0, 8)
		_145.PaddingRight = UDim.new(0, 8)
		_145.Parent = frame________________
	end

	local frame_________________ = Instance.new("Frame")
	frame_________________.Size = UDim2.new(1, 0, 1, -40)
	frame_________________.BackgroundTransparency = 1

	do
		do
			local _146 = Instance.new("UIListLayout")
			_146.Padding = UDim.new(0, 2)
			_146.Parent = frame_________________
		end

		do
			for i: number, name: string in members do
				local partying_ids: {any} = partying.ids
				rivet_top.member_row(name, partying_ids[i] or rivet_past_end(partying_ids, i), partying_ids[1] or rivet_past_end(partying_ids, 1)).Parent = frame_________________
			end
		end
	end

	frame_________________.Parent = frame________________
	local leave = rivet_top.small_button("Leave party", 0, 184)
	leave.Parent = frame________________

	leave.Activated:Connect(rivet_thread("`on` at screen.rivet:805", function()
		remote_leave_party:FireServer()
	end, true))

	return frame________________
end

function rivet_top.offer_lines(offer: {any}, mine: boolean)
	local scrollingframe__ = Instance.new("ScrollingFrame")
	scrollingframe__.Position = UDim2.new(0, 0, 0, 30)
	scrollingframe__.Size = UDim2.new(1, 0, 1, -100)
	scrollingframe__.BackgroundTransparency = 1
	scrollingframe__.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingframe__.CanvasSize = UDim2.new(0, 0, 0, 0)

	do
		do
			local _147 = Instance.new("UIListLayout")
			_147.Padding = UDim.new(0, 2)
			_147.Parent = scrollingframe__
		end

		@native local function _148()
			local function _149(stack: {any}, _150, index: number)
				local line_ = Instance.new("TextButton")
				line_.Size = UDim2.new(1, 0, 0, 24)
				line_.BackgroundColor3 = rivet_top.PANEL

				local function _151()
					line_.Text = `{rivet_top.Item_info(stack.item).name} x{stack.count}`
				end

				rivet_follow(line_, _151, rivet_shows[9], rivet_shows[10])
				line_.TextColor3 = rivet_top.LIGHT
				line_.Font = Enum.Font.SourceSans
				line_.TextScaled = true
				line_.TextXAlignment = Enum.TextXAlignment.Left
				line_.AutoButtonColor = mine
				line_.Parent = scrollingframe__
				rivet_made(_150, line_)

				line_.Activated:Connect(rivet_thread("`on` at screen.rivet:833", function()
					if mine then
						rivet_top.remote_take_down:FireServer(rivet_pack.take_down(index))
					end
				end, true))
			end

			for index: number, stack: {any} in offer.stacks do
				rivet_row(stack, _149, index)
			end
		end

		rivet_rows(scrollingframe__, _148, true, "deep", { scrolls = true, failed = true, name = true, story = true }, rivet_shows[23])
	end

	return scrollingframe__
end

function rivet_top.offer_side(title: string, offer: {any}, mine: boolean, x: number)
	local frame__________________ = Instance.new("Frame")
	frame__________________.Position = UDim2.new(x, 0, 0, 34)
	frame__________________.Size = UDim2.new(0.48, 0, 1, -84)
	frame__________________.BackgroundTransparency = 1

	do
		local _152 = Instance.new("TextLabel")
		_152.Size = UDim2.new(1, 0, 0, 26)
		_152.BackgroundTransparency = 1

		local function _153()
			if offer.ready then
				_152.Text = title .. " (ready)"
			else
				_152.Text = title
			end
		end

		rivet_follow(_152, _153, rivet_shows[22])

		local function _154()
			if offer.ready then
				_152.TextColor3 = rivet_top.STAMINA
			else
				_152.TextColor3 = rivet_top.LIGHT
			end
		end

		rivet_follow(_152, _154, rivet_shows[22])
		_152.Font = Enum.Font.SourceSansBold
		_152.TextScaled = true
		_152.Parent = frame__________________
	end

	rivet_top.offer_lines(offer, mine).Parent = frame__________________
	local gold = Instance.new("TextBox")
	gold.Position = UDim2.new(0, 0, 1, -62)
	gold.Size = UDim2.new(1, 0, 0, 28)
	gold.BackgroundColor3 = rivet_top.PANEL

	local function _155()
		gold.Text = `{offer.gold}`
	end

	rivet_follow(gold, _155, rivet_shows[21])
	gold.PlaceholderText = "gold"
	gold.TextColor3 = rivet_top.GOLD
	gold.Font = Enum.Font.SourceSansBold
	gold.TextScaled = true
	gold.TextEditable = mine
	gold.ClearTextOnFocus = false
	gold.Parent = frame__________________

	gold.FocusLost:Connect(rivet_thread("`on` at screen.rivet:872", function()
		if mine then
			rivet_top.remote_put_up_gold:FireServer(rivet_pack.put_up_gold(rivet_int_parse(gold.Text) or 0))
		end
	end, true))

	return frame__________________
end

function rivet_top.trade_window()
	local dealing: {any} = Dealing.record
	local them: string = dealing.with_name
	local frame___________________ = Instance.new("Frame")
	frame___________________.AnchorPoint = Vector2.new(0, 0.5)
	frame___________________.Position = UDim2.new(0, 16, 0.5, -40)
	frame___________________.Size = UDim2.new(0, 420, 0, 400)
	frame___________________.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame___________________.BackgroundTransparency = 0.1
	frame___________________.Visible = them ~= ""

	do
		local _156 = Instance.new("UICorner")
		_156.CornerRadius = UDim.new(0, 10)
		_156.Parent = frame___________________
	end

	do
		local _157 = Instance.new("UIPadding")
		_157.PaddingTop = UDim.new(0, 10)
		_157.PaddingLeft = UDim.new(0, 10)
		_157.PaddingRight = UDim.new(0, 10)
		_157.Parent = frame___________________
	end

	do
		local _158 = Instance.new("TextLabel")
		_158.Size = UDim2.new(1, 0, 0, 26)
		_158.BackgroundTransparency = 1

		local function _159()
			if dealing.counting then
				_158.Text = "Both ready: trading in a few seconds"
			else
				_158.Text = "Trading with " .. them
			end
		end

		rivet_follow(_158, _159, rivet_shows[24])

		local function _160()
			if dealing.counting then
				_158.TextColor3 = rivet_top.STAMINA
			else
				_158.TextColor3 = rivet_top.LIGHT
			end
		end

		rivet_follow(_158, _160, rivet_shows[24])
		_158.Font = Enum.Font.SourceSansBold
		_158.TextScaled = true
		_158.Parent = frame___________________
	end

	rivet_top.offer_side("You", dealing.mine, true, 0).Parent = frame___________________
	rivet_top.offer_side(them, dealing.theirs, false, 0.52).Parent = frame___________________
	local ready_ = rivet_top.small_button(if dealing.mine.ready then "Not ready" else "Ready", 0, 190)
	ready_.Parent = frame___________________
	local cancel = rivet_top.small_button("Cancel", 0.52, 190)
	cancel.Parent = frame___________________

	ready_.Activated:Connect(rivet_thread("`on` at screen.rivet:910", function()
		rivet_top.remote_set_ready:FireServer(not Dealing.record.mine.ready)
	end, true))

	cancel.Activated:Connect(rivet_thread("`on` at screen.rivet:914", function()
		rivet_top.remote_cancel_trade:FireServer()
	end, true))

	return frame___________________
end

@native function rivet_top.recipe_texts()
	local texts: {any} = {}

	for _, item: number in rivet_top.craftable() do
		local parts: {any} = {}

		for part: number, count_: number in table.clone(rivet_top.Item_info(item).recipe) do
			table.insert(parts, `{count_} {rivet_top.Item_info(part).name}`)
			rivet_show(rivet_shows[28])
		end

		texts[item] = table.concat(parts, ", ")
	end

	return texts
end

rivet_top.recipes = rivet_top.recipe_texts()

@native function rivet_top.can_make(item: number)
	for part: number, count_: number in rivet_top.Item_info(item).recipe do
		if rivet_top.held(Hero.record.bag, part) < count_ then
			return false
		end
	end

	return true
end

function rivet_top.recipe_row(item: number)
	local info: {any} = rivet_top.Item_info(item)
	local ready_: boolean = rivet_top.can_make(item)
	local frame____________________ = Instance.new("Frame")
	frame____________________.Size = UDim2.new(1, 0, 0, 48)
	frame____________________.BackgroundColor3 = rivet_top.PANEL
	frame____________________.BorderSizePixel = 0

	do
		local _161 = Instance.new("UICorner")
		_161.CornerRadius = UDim.new(0, 6)
		_161.Parent = frame____________________
	end

	do
		local _162 = Instance.new("ImageLabel")
		_162.Size = UDim2.new(0, 48, 0, 48)
		_162.BackgroundTransparency = 1
		_162.Image = info.icon
		_162.Parent = frame____________________
	end

	do
		local _163 = Instance.new("TextLabel")
		_163.Position = UDim2.new(0, 54, 0, 2)
		_163.Size = UDim2.new(1, -140, 0, 22)
		_163.BackgroundTransparency = 1
		_163.Text = info.name
		_163.TextColor3 = rivet_top.LIGHT
		_163.Font = Enum.Font.SourceSansBold
		_163.TextScaled = true
		_163.TextXAlignment = Enum.TextXAlignment.Left
		_163.Parent = frame____________________
	end

	do
		local _164 = Instance.new("TextLabel")
		_164.Position = UDim2.new(0, 54, 0, 24)
		_164.Size = UDim2.new(1, -140, 0, 20)
		_164.BackgroundTransparency = 1
		_164.Text = rivet_top.recipes[item] or ""
		_164.TextColor3 = if ready_ then rivet_top.GOLD else rivet_top.DIM
		_164.Font = Enum.Font.SourceSans
		_164.TextScaled = true
		_164.TextXAlignment = Enum.TextXAlignment.Left
		_164.Parent = frame____________________
	end

	local making = Instance.new("TextButton")
	making.AnchorPoint = Vector2.new(1, 0.5)
	making.Position = UDim2.new(1, -6, 0.5, 0)
	making.Size = UDim2.new(0, 76, 0, 32)
	making.BackgroundColor3 = if ready_ then rivet_top.EDGE else rivet_top.PANEL
	making.Text = "Craft"
	making.TextColor3 = if ready_ then rivet_top.LIGHT else rivet_top.DIM
	making.Font = Enum.Font.SourceSansBold
	making.TextScaled = true

	do
		do
			local _165 = Instance.new("UICorner")
			_165.CornerRadius = UDim.new(0, 6)
			_165.Parent = making
		end
	end

	making.Parent = frame____________________

	making.Activated:Connect(rivet_thread("`on` at screen.rivet:991", function()
		rivet_ask(remote_craft, "craft", rivet_pack.craft(item))
	end))

	return frame____________________
end

function rivet_top.craft_window()
	local frame_____________________ = Instance.new("Frame")
	frame_____________________.AnchorPoint = Vector2.new(0, 0.5)
	frame_____________________.Position = UDim2.new(0, 16, 0.5, -40)
	frame_____________________.Size = UDim2.new(0, 360, 0, 460)
	frame_____________________.BackgroundColor3 = Color3.fromRGB(24, 20, 30)
	frame_____________________.BackgroundTransparency = 0.1

	local function _166()
		frame_____________________.Visible = rivet_top.craft_open
	end

	rivet_follow(frame_____________________, _166, rivet_shows[8])

	do
		do
			local _167 = Instance.new("UICorner")
			_167.CornerRadius = UDim.new(0, 10)
			_167.Parent = frame_____________________
		end

		do
			local _168 = Instance.new("UIPadding")
			_168.PaddingTop = UDim.new(0, 10)
			_168.PaddingLeft = UDim.new(0, 10)
			_168.PaddingRight = UDim.new(0, 10)
			_168.Parent = frame_____________________
		end

		do
			local _169 = Instance.new("TextLabel")
			_169.Size = UDim2.new(1, 0, 0, 26)
			_169.BackgroundTransparency = 1
			_169.Text = "Crafting"
			_169.TextColor3 = rivet_top.LIGHT
			_169.Font = Enum.Font.SourceSansBold
			_169.TextScaled = true
			_169.Parent = frame_____________________
		end

		local scrollingframe___ = Instance.new("ScrollingFrame")
		scrollingframe___.Position = UDim2.new(0, 0, 0, 34)
		scrollingframe___.Size = UDim2.new(1, 0, 1, -44)
		scrollingframe___.BackgroundTransparency = 1
		scrollingframe___.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scrollingframe___.CanvasSize = UDim2.new(0, 0, 0, 0)

		do
			do
				local _170 = Instance.new("UIListLayout")
				_170.Padding = UDim.new(0, 4)
				_170.Parent = scrollingframe___
			end

			do
				for _, item: number in rivet_top.craftable() do
					rivet_top.recipe_row(item).Parent = scrollingframe___
				end
			end
		end

		scrollingframe___.Parent = frame_____________________
	end

	return frame_____________________
end

function rivet_top.fallen_window()
	local frame______________________ = Instance.new("Frame")
	frame______________________.Size = UDim2.new(1, 0, 1, 0)
	frame______________________.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	frame______________________.BackgroundTransparency = 0.4

	local function _171()
		frame______________________.Visible = Vitals.record.fallen
	end

	rivet_follow(frame______________________, _171, rivet_shows[18])

	do
		local _172 = Instance.new("TextLabel")
		_172.AnchorPoint = Vector2.new(0.5, 0.5)
		_172.Position = UDim2.new(0.5, 0, 0.4, 0)
		_172.Size = UDim2.new(0, 420, 0, 60)
		_172.BackgroundTransparency = 1
		_172.Text = "You have fallen"
		_172.TextColor3 = rivet_top.LIGHT
		_172.Font = Enum.Font.SourceSansBold
		_172.TextScaled = true
		_172.Parent = frame______________________
	end

	local home = Instance.new("TextButton")
	home.AnchorPoint = Vector2.new(0.5, 0.5)
	home.Position = UDim2.new(0.5, 0, 0.55, 0)
	home.Size = UDim2.new(0, 320, 0, 50)
	home.BackgroundColor3 = rivet_top.EDGE
	home.Text = "Return to Mushtown (lose 10% gold)"
	home.TextColor3 = rivet_top.LIGHT
	home.Font = Enum.Font.SourceSansBold
	home.TextScaled = true

	do
		do
			local _173 = Instance.new("UICorner")
			_173.CornerRadius = UDim.new(0, 8)
			_173.Parent = home
		end
	end

	home.Parent = frame______________________

	home.Activated:Connect(rivet_thread("`on` at screen.rivet:1065", function()
		remote_go_home:FireServer()
	end, true))

	return frame______________________
end

do
	local function _174()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screen.rivet:1073")

		if gui == nil then
			return
		end

		input_Menus_actions.bag.Pressed:Connect(rivet_thread("`on` at screen.rivet:1075", function()
			rivet_top.bag_open = not rivet_top.bag_open
			rivet_top.picked = nil
			rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[4])
		end, true))

		input_Menus_actions.stats.Pressed:Connect(rivet_thread("`on` at screen.rivet:1080", function()
			rivet_top.stats_open = not rivet_top.stats_open
			rivet_top.shop_open = false
			rivet_top.craft_open = false
			rivet_show_sets(nil, nil, rivet_shows[3], rivet_shows[7], rivet_shows[8])
		end, true))

		input_Menus_actions.craft.Pressed:Connect(rivet_thread("`on` at screen.rivet:1086", function()
			rivet_top.craft_open = not rivet_top.craft_open
			rivet_top.stats_open = false
			rivet_top.shop_open = false
			rivet_show_sets(nil, nil, rivet_shows[3], rivet_shows[7], rivet_shows[8])
		end, true))

		rivet_tag_signal("Chest", "Part", true):Connect(rivet_thread("`on` at screen.rivet:1092", function(chest_)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Open"
			prompt.ObjectText = "Chest"
			prompt.MaxActivationDistance = 10
			prompt.HoldDuration = 0.5
			prompt.RequiresLineOfSight = false
			prompt.Parent = chest_

			prompt.Triggered:Connect(rivet_thread("`on` at screen.rivet:1102", function()
				rivet_ask(remote_open_chest, "open_chest", chest_)
			end))
		end, true))

		rivet_tag_signal("Keeper", "Part", true):Connect(rivet_thread("`on` at screen.rivet:1107", function(keeper)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Shop"

			local function _175()
				prompt.ObjectText = rivet_Keeper_name(keeper)
			end

			rivet_follow(prompt, _175, rivet_shows[35])
			prompt.MaxActivationDistance = 12
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.Parent = keeper

			prompt.Triggered:Connect(rivet_thread("`on` at screen.rivet:1117", function()
				rivet_top.shop_open = true
				rivet_top.stats_open = false
				rivet_top.bag_open = true
				rivet_show_sets(nil, nil, rivet_shows[2], rivet_shows[3], rivet_shows[7])
			end, true))

			prompt.PromptHidden:Connect(rivet_thread("`on` at screen.rivet:1123", function()
				rivet_top.shop_open = false
				rivet_show(rivet_shows[7])
			end, true))
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:1128", function(player, character, life)
			if player ~= me then
				return
			end

			local humanoid = rivet_child_sure(character, "Humanoid")
			rivet_top.health = humanoid.Health
			rivet_top.max_health = humanoid.MaxHealth

			rivet_tie(humanoid.HealthChanged:Connect(rivet_thread("`on` at screen.rivet:1137", function(now: number)
				rivet_top.health = now
				rivet_top.max_health = humanoid.MaxHealth
			end, true)), life)

			rivet_tie(humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(rivet_thread("`on` at screen.rivet:1142", function()
				rivet_top.max_health = humanoid.MaxHealth
			end, true)), life)

			life:Connect(rivet_thread("`on` at screen.rivet:1146", function()
				rivet_top.health = 0
			end, true))
		end, true))

		rivet_live.spawned():Connect(rivet_thread("`on` at screen.rivet:1152", function(player, character, life)
			if player == me then
				return
			end

			local root = rivet_child_sure(character, "HumanoidRootPart")
			local asking_party = Instance.new("ProximityPrompt")
			asking_party.ActionText = "Invite to party"
			asking_party.ObjectText = player.Name
			asking_party.MaxActivationDistance = 12
			asking_party.HoldDuration = 0
			asking_party.RequiresLineOfSight = false
			asking_party.Parent = root
			rivet_tie({ Disconnect = function() asking_party:Destroy() end }, life)
			local asking_trade = Instance.new("ProximityPrompt")
			asking_trade.ActionText = "Trade"
			asking_trade.ObjectText = player.Name
			asking_trade.KeyboardKeyCode = Enum.KeyCode.F
			asking_trade.GamepadKeyCode = Enum.KeyCode.ButtonB
			asking_trade.UIOffset = Vector2.new(0, 80)
			asking_trade.MaxActivationDistance = 12
			asking_trade.HoldDuration = 0
			asking_trade.RequiresLineOfSight = false
			asking_trade.Parent = root
			rivet_tie({ Disconnect = function() asking_trade:Destroy() end }, life)

			asking_party.Triggered:Connect(rivet_thread("`on` at screen.rivet:1180", function()
				remote_invite:FireServer(player)
			end, true))

			asking_trade.Triggered:Connect(rivet_thread("`on` at screen.rivet:1184", function()
				rivet_top.remote_ask_trade:FireServer(player)
				rivet_top.bag_open = true
				rivet_show(rivet_shows[2])
			end, true))
		end, true))

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Vesteria"
		screengui.ResetOnSpawn = false
		screengui.IgnoreGuiInset = true

		do
			rivet_top.hud().Parent = screengui
			rivet_top.skill_bar().Parent = screengui
			rivet_top.stamina_bar().Parent = screengui
			rivet_top.bag_window().Parent = screengui
			rivet_top.stats_window().Parent = screengui
			rivet_top.shop_window().Parent = screengui
			rivet_top.craft_window().Parent = screengui
			rivet_top.party_window().Parent = screengui
			rivet_top.trade_window().Parent = screengui
			rivet_top.prompt_window().Parent = screengui

			local function _176()
				remote_join_party:FireServer()
			end

			local function _177()
				remote_turn_down:FireServer()
			end

			rivet_top.asking(Partying.record.invite_from .. " invites you to their party", Partying.record.invite_from ~= "", _176, _177).Parent = screengui

			local function _178()
				rivet_top.remote_accept_trade:FireServer()
				rivet_top.bag_open = true
				rivet_show(rivet_shows[2])
			end

			local function _179()
				rivet_top.remote_turn_down_trade:FireServer()
			end

			rivet_top.asking(Dealing.record.asked_from .. " wants to trade", Dealing.record.asked_from ~= "", _178, _179).Parent = screengui
			rivet_top.fallen_window().Parent = screengui

			do
				local _180 = Instance.new("TextLabel")
				_180.AnchorPoint = Vector2.new(0.5, 0)
				_180.Position = UDim2.new(0.5, 0, 0, 60)
				_180.Size = UDim2.new(0, 500, 0, 30)
				_180.BackgroundTransparency = 1
				_180.AutoLocalize = false
				_180.RichText = true

				local function _181()
					_180.Text = rivet_top.note
				end

				rivet_follow(_180, _181, rivet_shows[1])
				_180.TextColor3 = rivet_top.LIGHT
				_180.TextStrokeTransparency = 0.3
				_180.Font = Enum.Font.SourceSansBold
				_180.TextScaled = true
				_180.Parent = screengui
			end
		end

		screengui.Parent = gui
	end

	_174()
end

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
			scroll = rivet_top.Effect_scroll,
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
	["stats"] = {},
	["levels"] = {
		exp_for_level = rivet_top.exp_for_level,
		exp_to_next_level = rivet_top.exp_to_next_level,
		stat_points = rivet_top.stat_points,
	},
	["loot"] = {},
	["hero"] = {
		held = rivet_top.held,
		Stack = {
			plain = rivet_top.Stack_plain,
			title = rivet_top.Stack_title,
		},
	},
	["chests"] = {},
	["craft"] = {
		craftable = rivet_top.craftable,
	},
	["party"] = {},
	["foes"] = {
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
	["gather"] = {
		Source = {
			Oak = 0,
			Rock = 1,
			CopperRock = 2,
		},
	},
	["fishing"] = {},
	["fight"] = {},
	["moves"] = {},
	["shop"] = {
		shelf = rivet_top.shelf,
		price = rivet_top.price,
	},
	["skills"] = {
		icon_of = rivet_top.icon_of,
		Skill = {
			Regeneration = 0,
			GroundSlam = 1,
			info = rivet_top.Skill_info,
		},
	},
	["scrolls"] = {},
	["writing"] = {},
	["trade"] = {},
	["world"] = {},
}
