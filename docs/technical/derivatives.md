# محاسبه مشتقات

## ۱. فایل مسئول

پیاده‌سازی مشتقات در `newton_method_simple/src/derivatives/compute_derivatives.m` قرار دارد. دو فایل `compute_gradient.m` و `compute_hessian.m` در نسخه فعلی صرفاً جای‌نگهدار هستند و فراخوانی نمی‌شوند.

## ۲. گرادیان

برای تابع اسکالر \(f(x_1,x_2)\)، ژاکوبین سطری تابع با `jacobian` محاسبه و سپس ترانهاده می‌شود تا گرادیان ستونی به دست آید:

\[
\nabla f(x)=\begin{bmatrix}\partial f/\partial x_1\\\partial f/\partial x_2\end{bmatrix}.
\]

در کد:

```matlab
jacobian_symbolic = jacobian(f_symbolic, vars).';
```

## ۳. هسین

هسین از ژاکوبین گرادیان محاسبه می‌شود:

\[
\nabla^2 f(x)=\begin{bmatrix}
\partial^2 f/\partial x_1^2 & \partial^2 f/\partial x_1\partial x_2\\
\partial^2 f/\partial x_2\partial x_1 & \partial^2 f/\partial x_2^2
\end{bmatrix}.
\]

در کد:

```matlab
hessian_symbolic = jacobian(jacobian_symbolic, vars);
```

## ۴. تبدیل عبارت نمادین به تابع عددی

`matlabFunction` سه تابع عددی برای مقدار تابع هدف، گرادیان و هسین می‌سازد. سپس توابع پوششی تعریف می‌شوند تا ورودی را به بردار سطری تبدیل کنند، خروجی گرادیان را ستونی کنند و هسین را به ماتریس `2-by-2` بازآرایی کنند.

```matlab
f_handle    = @(x) f_raw(x(:).');
grad_handle = @(x) reshape(grad_raw(x(:).'), [], 1);
hess_handle = @(x) reshape(hess_raw(x(:).'), 2, 2);
```

این یکسان‌سازی شکل ورودی و خروجی باعث می‌شود الگوریتم نیوتن بتواند نقطه را به‌صورت بردار ستونی نگه دارد.

## ۵. خروجی ساختار مشتقات

- `objective`: تابع هدف نمادین.
- `jacobian`: گرادیان نمادین ستونی.
- `hessian`: هسین نمادین `2-by-2`.

Handler علاوه بر این‌ها `gradient` را برابر `jacobian` قرار می‌دهد تا گزارش‌گیر از این نام استفاده کند.

## ۶. وابستگی

این بخش به Symbolic Math Toolbox وابسته است. آماده‌سازی محیط نیز یک مثال مشتق‌گیری نمادین و تبدیل آن به تابع عددی را اجرا می‌کند تا کارکرد مسیر مشتقات بررسی شود.
