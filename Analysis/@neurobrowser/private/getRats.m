function [x]=getRats(expr,op)

if ~op
	% get all experimenters
	
	[s,x]=bdata('select max(sessiondate) as a, ratname from sessions where experimenter="{S}" group by ratname order by a desc, ratname',expr);
else
	[s,x]=bdata('select max(sessiondate) as a, ratname from sessions where experimenter="{S}" and sessid in (select distinct(sessid) from spktimes) group by ratname order by a desc, ratname',expr);
end	