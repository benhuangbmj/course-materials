local utils = {}
math.randomseed(os.time())
function utils.genRandom(a, b, sign, noOne, noZero)
	a = a or -10
	b = b or 10
	if noZero == nil or noZero == true then
		noZero = 0
	end
	output =  math.random(a,b)
	if noZero ~= false then
		while output == noZero or output == 0 do
			output =  math.random(a,b)
		end
	end
	output = normalizeCoeff(output, sign, noOne)
	return output
end

function normalizeCoeff(output, sign, noOne)
	if sign == true then
		output = string.format("%+d", output)
	end
	if noOne then
		if output == "1" or output == "+1"  or output == 1 then
			if sign then
				output = "+"
			else 
				output = ""
			end
		elseif output == "-1" or output == -1 then
			output ="-"
		end
	end	
	return output
end
utils.normalizeCoeff = normalizeCoeff
function utils.genVersion() 
	tex.print("\\ \\par\\vskip -3em\\noindent Version: " .. os.time()+math.random(-99999,99999) .. "\\vspace{1em}\\par")
end
function utils.printFraction(b, e) 
	if e >= 0 then
		return math.floor(b^e)
	else
		return "\\frac{1}{" .. math.floor(b^(-e)) .. "}"
	end
end
function utils.permuteTable(tbl)
	local n = #tbl
	for i = 1, n do
		local j = math.random(1,n)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end	
end

function findInTable(tbl, target) 
	for i = 1, #tbl do
		if tbl[i] == target then
			return i
		end
	end
	return nil
end

function utils.randomizeChoices(n)
	local output = {}
	for i = 1, n do
		table.insert(output, i)
	end
	utils.permuteTable(output)
	local answer = findInTable(output, 1)
	return output, answer
end

function utils.printChoices(choices, answers, columns)
	local indices, answer = utils.randomizeChoices(#choices)
	table.insert(answers, answer)
		if columns then
		local ratio = 1/columns
		local dim = "p{" .. ratio .. "\\textwidth}"
		local layout = string.rep(dim, columns)
		tex.print("\\renewcommand{\\arraystretch}{1.5}\\begin{tabular}{".. layout .. "}")
		for j, i in ipairs(indices) do 
			tex.print(string.format("(%s) %s ", j, choices[i])) 
			if j%columns ~= 0 then
				tex.print("&")
			elseif j < #indices then
				tex.print("\\\\")
			end
		end
		tex.print("\\end{tabular}\\renewcommand{\\arraystretch}{1}")
	else 
		 tex.print("\\begin{enumerate}[label=(\\arabic*), leftmargin=*, itemsep=1em]")
		 for _, i in ipairs(indices) do 
			tex.print(string.format("\\item %s ", choices[i])) 	
		end
		 tex.print("\\end{enumerate}")
	end
end
function utils.printAnswerKey(ansewrs, version)
	tex.print("\\noindent\\textbf{Answer Key (V" .. version[1] .. "):}\\begin{enumerate}")
	for _, answer in ipairs(answers) do
		tex.print("\\item (".. answer .. ")")
	end
	tex.print("\\end{enumerate}")
end
function utils.updateVersion(version)
	version[1] = version[1] + 1
end
function utils.generateAnswerKeyFile(fileName, version, answers)
	local parse = {"A","B","C","D"}
	local file=io.open("answer_key_" .. fileName .. "_V" .. version[1] .. ".csv", "w")
	for i, answer in ipairs(answers) do
        file:write(table.concat({"q"..i, parse[answer]}, ",") .. "\n")
    end
    file:close()
end
return utils