<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Skint<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Skint is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Skint runs them , and they import themselves the libraries of R7RS that they use).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The first version of Scheme+ for <a href="https://github.com/false-schemers/skint" target="_blank">Skint</a> , the small and
fast interpreter of R7RS Scheme written in C , at the level of the version 23.0 of the other versions : the libraries of Scheme+
and the parser are translated from the s7 version , with the same features : infix with operator precedence (Pratt parser) ,
chained comparisons that evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and
slices , def with return , overloading , the pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration
<code>(declare-literal op ...)</code> , the type annotation (ANNOTATION-ON) and the loops for , while and do ... while
translated with it into loops with arguments (the pragmas LOOPS-OFF / LOOPS-ON). The programs can also be written with the
sweet-expressions (SRFI 110).</p>
<p><b>The macros of Skint are only those of syntax-rules</b> , and several macros of Scheme+ are procedures. The parser of Scheme+
for Skint contains then an expander of R7RS , with hygienic macros (expander/) : <b>the converted program is plain Skint code</b> ,
where all the macros of Scheme+ and of the program are expanded and the libraries written with the program. A program is written
in R7RS , as for the other versions of Scheme+.</p>

<h3>Requirements and build</h3>
<p><b>Skint 0.8.5</b> (developed and tested with this version , configured with <code>--use-tower --use-unicode</code> : integers
without limit , characters of Unicode ; on x86-64 under <b>Linux</b>) , and nothing else : the procedures of SRFI 1 , 8 , 13 , 25 and
69 that Scheme+ uses are in its files. An other version of Skint may not work : make uses the compiler of Skint , that is in its
library (skint hidden). In the directory of Scheme+ for Skint :</p>
<pre>
make SKINT=/path/to/skint
</pre>
<p>expands the 75 libraries of Scheme+ in lib/ and compiles them for the virtual machine of Skint , in about 2 seconds : a program
starts in less than 0.1 s , a conversion takes 0.2 to 0.5 s. When skint is in the PATH , <code>make</code> alone is enough ; the path is kept
in the file .skint , used by the parsers , the tests and the examples.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4skint</b> (&lt;dir&gt; is the directory of Scheme+ for Skint) :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4skint program+.scm &gt; program.scm
&lt;dir&gt;/skint+ program.scm arguments ...
</pre>
<p><b>skint+</b> is a script that runs Skint on the converted program , with its arguments (command-line of R7RS) ; <code>skint
program.scm arguments ...</code> does the same. The converted program loads lib/scheme+.code (the runtime of Scheme+) in the
directory of Scheme+ for Skint , or in the one given by the environment variable SCHEME_PLUS_SKINT.</p>
<p>The options of the parser : <b>--verbose</b> , <b>--help</b> , <b>-I directory</b> (the libraries of the program) ,
<b>--prefix</b> (the program in prefix Scheme with the macros not expanded , to read it). The comments are not copied into the
converted file. The parser gives , before the expansion of the macros , the same code as the parser of Racket
(curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+ in curly infix of its tests , and on their 21 programs with the type annotation.</p>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A program imports itself the libraries of R7RS that it uses</b> : <code>(scheme base)</code> , <code>(scheme
write)</code> for display , <code>(scheme inexact)</code> for sqrt , exp , sin ... , <code>(scheme cxr)</code> for caddr ,
<code>(scheme char)</code> , <code>(scheme read)</code> , <code>(scheme case-lambda)</code> ... All the imports are at the
beginning of the program. The other procedures of Skint are in the library <code>(skint base)</code> , always with only :
<code>(import (only (skint base) box unbox))</code>. The other libraries given with Skint (srfi/) can not be imported by a program
of Scheme+.</p>
<p><b>A library of the program</b> (define-library) is converted as a program , in a file lib/NAME.sld for example (a library
(my lib) in lib/my/lib.sld) ; the parser finds it with <b>-I lib</b> and writes it in the converted program , that is then a
single file. The <a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural
network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... In the converted program <b>they are the generic operations of Skint</b> (+ , * , sqrt ... , that a program
that overloads + does not change) and vector-ref , vector-set! ... : the gain is that nothing looks for the type of the
operands (overloading , square brackets) at the execution. As in Guile and Gauche , <b>they do not check the types</b> : an
exact 3 given for a flonum gives the result of the generic operation , not an error. For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x) (+ 1.0 (* x (+ 2.0 (* x 3.0)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p>The times of the benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+
for Racket , <b>examples/benchmarks/run-benchmarks.sh</b>) , in ms (the median of 3 elapsed times , on the performance
cores , each run alone) , without the annotation and with
it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>integers (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>1020</td><td>3260</td><td>2780</td><td>630</td></tr>
<tr><td>Scheme+ without the annotation</td><td>1190 / 970</td><td>3350 / 12550</td><td>2750 / 3670</td><td>620 / 640</td></tr>
<tr><td>Scheme+ with the annotation</td><td>1110 / 1040</td><td>3410 / 3310</td><td>2800 / 2670</td><td>620 / 610</td></tr>
</table>
<p>All the versions give the same results. With the annotation a program of Scheme+ in infix runs at the speed of the same
program written in Scheme. Without it , the square brackets (that find the type of the container at each access) and the variables
assigned by the loop for make the product of matrices in infix about 4 times slower. Twelve other programs , most of them from the
R7RS benchmarks of Larceny , are in <a href="examples/benchmarks/r7rs/README.md">examples/benchmarks/r7rs</a> , in Scheme and in
Scheme+ with the annotation (<b>run-r7rs.sh</b>).</p>
<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Skint : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4skint , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4skint program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the reader of R7RS. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4skint.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program , and for a name used and not defined.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the value of its name imported by the program , or from a library given
by its name : <code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. A library that
overloads an operator excludes it from its imports and exports it , and the programs that use it exclude it from their
other imports (see <a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural
network). A procedure defined before the overload keeps the original operator.</li>
<li><b>There are no keyword arguments</b> : the optional parameters are those of R7RS , a rest parameter (<code>(define (f
a . r) ...)</code>) or case-lambda.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ skint-names) format))</code>.</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of Skint</h3>
<ul>
<li>The integers have no limit , <code>{2 ** 70}</code> is 1180591620717411303424 , the rationals and the complex numbers are
exact as in Racket ; a flonum divided by zero is +inf.0 , also by the exact 0 (<code>(/ 1.0 0)</code> , an error in Racket).</li>
<li><b>The characters are those of Unicode</b> , in the strings and in the names (<code>x₁</code> , <code>ηₛ</code> , <code>·</code>).
In a long string that has characters outside ASCII , the procedures of Skint that go through all the characters (string-ref in a loop
, string-map , string-for-each) are slow : 0.3 to 0.6 s for 15000 characters. string-&gt;list , list-&gt;string , read-string and read-line are
written again in Scheme+ and are fast.</li>
<li><b>A variable defined nowhere</b> has a value in Skint , a symbol , without any error : the parser writes a warning , and the
converted program stops with an error when it uses the variable. A variable used before its definition is not seen.</li>
<li>peek-char of Skint 0.8.5 loses the characters outside ASCII of a string port (open-input-string) , not those of a file.</li>
<li>call/cc copies the stack of Skint : a return (def) in a procedure called at a great depth of recursion is slower.</li>
<li><b>A macro of the program</b> is written with syntax-rules , or with syntax-case (the one of Scheme+) :
<pre>
(import (scheme base) (scheme write) (Scheme+) (Scheme+ syntax-case))

(define-syntax add2
  (syntax-case-transformer
    (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre>
or with er-macro-transformer (<code>(import (only (skint base) er-macro-transformer))</code>).</li>
<li>When an error stops a program , Skint writes the message on stderr and ends with the exit code 1.</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for s7 translated for Skint (<b>tests/run-tests.sh</b>) : 801 checks , all pass ;
the checks of the annotation with a library
(tests/annotation.sh) and of the place of the errors of reading (tests/errors.sh) ; then the test suite of the sweet-expression
reader of the <a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/sweet-testsuite.sh ,
456 tests : all pass in the strict SRFI 105 mode ; in the mode of Scheme+ 449 pass , the 7 others are the curly brackets read as
infix with precedence , as in the other versions). The checks of rackunit are counted by the library (tests rackunit) of
tests/rackunit.sld , each failed check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted by <b>make</b> (the <a href="examples/Makefile">Makefile</a>) , or by
<b>make examples</b> in the directory of Scheme+ for Skint : the converted files and the converted library are in
output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4skint%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4skint+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed : the results are the same at each run.
<b>make retro</b> (a little more than a minute : the network SINE learns in 55 s).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
