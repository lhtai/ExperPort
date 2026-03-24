function test_matirx_upload(varargin)
% usage 1: test_matirx_upload
%          direct upload default matrix (size:2048x10)
% usage 2: test_matirx_upload(n_row,ncol)
%          upload matrix with size: n_row x n_col
% made by Lung-Hao Tai, 20070606
if nargin==0
    mat=zeros(2048,10);
elseif nargin==2
    mat=zeros(varargin{1},varargin{2});
else
    error('number of input must be zero or two scalar');
end

global FakeActiveXObjects;

xhandle = Getparam('rpbox','RP');
id = find(strcmp(FakeActiveXObjects(1,:), 'xhandle'));
mid = find(strcmp(FakeActiveXObjects(:,id), xhandle));
machine = FakeActiveXObjects{mid,  find(strcmp(FakeActiveXObjects(1,:), 'rp_machine'))};
machine = SetStateMatrix(machine, mat);
