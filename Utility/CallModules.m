function CallModules(seq,action)

global exper



	for n=1:length(seq)
        whichseq = which(seq{n});
        seq{n} = whichseq(end-length(seq{n})-1:end-2);
        eval(sprintf('%s(''%s'');',seq{n},action));

%		CallModule(seq{n},action);

	end