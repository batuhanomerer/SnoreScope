function w=fitHead(E,y,reg)
% Fit a binary classifier to unit-length YAMNet embeddings.
% Classification loss plus L2 regularization. The final weight is the intercept.
A=[double(E),ones(size(E,1),1)];
y=double(y(:)); w=zeros(size(A,2),1);
S=[]; Y=[]; rho=[];
[f,g]=objective(w);
% Limited-memory BFGS runs without Optimization Toolbox.
for iteration=1:160
    if norm(g,inf)<1e-5, break; end
    q=g; m=numel(rho); alpha=zeros(1,m);
    for j=m:-1:1
        alpha(j)=rho(j)*(S(:,j)'*q);
        q=q-Y(:,j)*alpha(j);
    end
    if m>0
        q=q*((S(:,m)'*Y(:,m))/(Y(:,m)'*Y(:,m)));
    end
    for j=1:m
        q=q+S(:,j)*(alpha(j)-rho(j)*(Y(:,j)'*q));
    end
    step=1;
    while true
        s=-step*q;
        [f2,g2]=objective(w+s);
        if f2<=f+1e-4*(g'*s) || step<1e-12, break; end
        step=step/2;
    end
    v=g2-g;
    if s'*v>1e-12
        if m==10
            S=S(:,2:end); Y=Y(:,2:end); rho=rho(2:end);
        end
        S=[S,s]; Y=[Y,v]; rho=[rho,1/(s'*v)]; %#ok<AGROW>
    end
    w=w+s; g=g2; f=f2;
end
assert(all(isfinite(w)),'Training failed.');
    function [loss,grad]=objective(b)
        z=A*b;
        vreg=[b(1:end-1);0];
        loss=sum(max(z,0)+log1p(exp(-abs(z)))-y.*z)+0.5*reg*(vreg'*vreg);
        grad=A'*(1./(1+exp(-z))-y)+reg*vreg;
    end
end
