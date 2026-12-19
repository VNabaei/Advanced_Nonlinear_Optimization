# معماری و جریان اجرای برنامه

## ۱. نمای کلی

پروژه از یک نقطه ورود در ریشه و یک ماژول اصلی با نام `newton_method_simple` تشکیل شده است. مسئولیت‌ها میان لایه‌های الگوریتم، مشتقات، اعتبارسنجی، تحلیل نقاط بحرانی، مصورسازی و گزارش‌گیری تفکیک شده‌اند.

## ۲. درخت ماژول‌ها

```text
main.m
setup_project.m
define_problem.m
newton_method_simple/
├── src/
│   ├── config.m
│   ├── newton_method_handler.m
│   ├── newton_method.m
│   ├── derivatives/
│   │   ├── compute_derivatives.m
│   │   ├── compute_gradient.m       (جای‌نگهدار)
│   │   └── compute_hessian.m        (جای‌نگهدار)
│   ├── validation/
│   │   ├── validate_inputs.m
│   │   ├── validate_options.m
│   │   └── validate_results.m
│   └── analysis/
│       ├── find_critical_points.m
│       └── classify_critical_points.m
├── visualization/
│   ├── plot_contour.m
│   ├── plot_objective_surface.m
│   ├── plot_convergence.m
│   └── plot_contour_test.m
└── reporting/
    ├── generate_report.m
    ├── save_figures.m
    ├── save_history.m
    └── save_results.m
```

## ۳. جریان کنترل

```text
main.m
  ├── افزودن ریشه پروژه به مسیر
  ├── setup_project()
  ├── problem = define_problem()
  └── newton_method_handler(f, vars, x0)
        ├── config()
        ├── validate_inputs()
        ├── validate_options()
        ├── compute_derivatives()
        ├── newton_method()
        ├── validate_results()
        ├── find_critical_points()
        ├── classify_critical_points()
        ├── ساخت پوشه اجرای یکتا
        ├── plot_contour()
        ├── plot_objective_surface()
        ├── plot_convergence()
        ├── save_figures()
        ├── generate_report()
        ├── save_results()
        └── save_history()
```

## ۴. قرارداد داده بین لایه‌ها

### ورودی مسئله

ساختار خروجی `define_problem` سه فیلد دارد:

- `f`: عبارت نمادین اسکالر تابع هدف.
- `vars`: بردار دو متغیر نمادین.
- `x0`: بردار عددی شامل دو مؤلفه نقطه شروع.

### مشتقات

`compute_derivatives` چهار خروجی می‌دهد: تابع عددی هدف، تابع عددی گرادیان، تابع عددی هسین و ساختار مشتقات نمادین. ساختار مشتقات شامل `objective`، `jacobian` و `hessian` است. Handler یک نام مستعار `gradient` نیز برابر `jacobian` اضافه می‌کند تا گزارش‌گیری بتواند آن را چاپ کند.

### نتایج الگوریتم

`newton_method` ساختاری شامل `x_final`، `f_final`، `iterations`، `converged`، سه تاریخچه و `exit_message` برمی‌گرداند. Handler سپس اطلاعات مسئله، مشتقات، تحلیل، مسیر خروجی و اطلاعات ذخیره نمودارها/گزارش را به آن اضافه می‌کند.

### تحلیل نقاط بحرانی

خروجی `find_critical_points` شامل نقاط بحرانی عددی، ژاکوبین نمادین، جواب‌های نمادین و وضعیت تحلیل است. تابع طبقه‌بندی فیلدهای مربوط به طبقه‌بندی و وضعیت آن را اضافه می‌کند.

## ۵. مسیر خروجی

Handler ریشه پروژه را از مسیر خود فایل `newton_method_handler.m` استخراج می‌کند؛ بنابراین مسیر خروجی وابسته به پوشه جاری MATLAB نیست. برای هر اجرا پوشه‌ای در `results/Newton_Simple` با نام زمان‌دار ایجاد می‌شود.

## ۶. نکات معماری و موارد خارج از جریان اصلی

- `compute_gradient.m` و `compute_hessian.m` فعلاً فقط شامل توضیح پیاده‌سازی آینده‌اند.
- `plot_contour_test.m` فایل آزمایشی مستقل است و Handler آن را فراخوانی نمی‌کند.
- `config.m` تنظیمات ثابت داخلی را فراهم می‌کند.
- `setup_project.m` با `restoredefaultpath` مسیر MATLAB را به مسیر پیش‌فرض بازمی‌گرداند و سپس مسیرهای لازم پروژه را اضافه می‌کند؛ این رفتار می‌تواند مسیرهای سفارشی قبلی کاربر را از Path حذف کند.
- `save_figures.m` در نسخه فعلی شکل‌ها را ذخیره می‌کند، اما قطعه کد بستن شکل‌ها کامنت شده است.
