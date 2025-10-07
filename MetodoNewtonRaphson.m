clear; clc; close all;

% ---- Función (puedes cambiarla por la del taller) ----
f = 'x^3 - 6*x^2 + 11*x - 6';                 % Función dependiente de x (string)
fs  = str2sym(f);                 % A simbólica
vs  = symvar(fs,1);               % Detecta la variable simbólica (toma 1a var)
dfs = diff(fs,vs,1);              % Derivada simbólica f'(x)

% ---- Parámetros de iteración ----
xi0   = 2.3;                        % Valor inicial
Niter = 100;                      % Máximo de iteraciones
Tol_x = 1e-5;                     % Tolerancia (%) para |x_{n+1}-x_n| / |x_{n+1}| * 100
Tol_f = 1e-5;                     % Tolerancia absoluta en |f(x)| (eje y)

% ---- Preparar contenedores ----
xi = NaN(Niter+1,1);
ea = NaN(Niter+1,1);              % error relativo porcentual
xi(1) = xi0;

% ---- Gráfica base ----
fplot(fs,'k-','LineWidth',2); grid on; hold on;
title(['Newton–Raphson:  ', f],'Interpreter','none');
xlabel('x'); ylabel('f(x)');
xlim([-5 5]); ylim([-5 5]);
line(xlim,[0 0],'Color','k','LineStyle','--');   % Eje X
line([0 0],ylim,'Color','k','LineStyle','--');   % Eje Y

objPoint = plot(xi(1), double(subs(fs,vs,xi(1))), 'ko', 'MarkerFaceColor','b');
fprintf('Punto inicial x0 = %.8f, f(x0) = %.8f\n', xi(1), double(subs(fs,vs,xi(1))));
fprintf('Presiona una tecla para continuar\n'); pause;

osc = 0;   % contador de oscilaciones simples (x_{n+1} == x_{n-1})

for i = 1:Niter
    fseval = double(subs(fs, vs, xi(i)));
    dfdx   = double(subs(dfs,vs, xi(i)));
    
    if dfdx == 0
        error('f''(x) = 0 en x = %.8f. No se puede continuar (división por cero). Cambia x0.', xi(i));
    end
    
    % Iteración Newton-Raphson
    xi(i+1) = xi(i) - fseval/dfdx;
    ea(i+1) = abs((xi(i+1) - xi(i))/xi(i+1)) * 100;   % error relativo porcentual
    
    % Recta tangente en (xi, f(xi)): y = m x + b,  m = f'(xi),  b = f(xi) - m*xi
    m = dfdx;  b = fseval - m*xi(i);
    dfunc = m*vs + b;  % simbólica de la recta
    
    % ---- Visualización de la iteración ----
    pNew  = plot(xi(i+1), double(subs(fs,vs,xi(i+1))), 'ko', 'MarkerFaceColor','r');
    pTan  = fplot(dfunc, xlim, 'r');                   % recta tangente
    pDrop = plot([xi(i+1) xi(i+1)], [0 double(subs(fs,vs,xi(i+1)))], 'r--');
    
    fprintf('Iter %02d: x = %.10f  f(x) = %.3e  |er| = %.3e %%\n', ...
            i, xi(i+1), double(subs(fs,vs,xi(i+1))), ea(i+1));
    fprintf('Presiona una tecla para continuar\n'); pause;
    
    % actualizar punto azul y limpiar auxiliares
    delete(pNew); delete(pTan); delete(pDrop);
    set(objPoint,'MarkerFaceColor','w');
    objPoint = plot(xi(i+1), double(subs(fs,vs,xi(i+1))), 'ko', 'MarkerFaceColor','b');
    
    % ---- Criterios de parada ----
    if ea(i+1) < Tol_x || abs(double(subs(fs,vs,xi(i+1)))) < Tol_f || isnan(ea(i+1))
        fprintf('Convergencia alcanzada:\n');
        break;
    end
end

% ---- Resultados ----
Raiz            = xi(find(~isnan(xi),1,'last'));
Error_relativo  = ea(find(~isnan(ea),1,'last'));
Numero_iter     = i;

fprintf('\n==== Resultados ====\n');
fprintf('Raíz aproximada     : %.12f\n', Raiz);
fprintf('Error relativo (%%)  : %.6e\n', Error_relativo);
fprintf('Iteraciones usadas   : %d\n', Numero_iter);