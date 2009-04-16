/* 
 * Converts XML files containing ODF test scenarios to an HTML file
 * 
 * Requires Groovy 1.6 and Java SE 6
 *
 * 2009-04-16 Bart Hanssens, Fedict
 * For the OASIS OIC TC
 * EUPL v1.1
 */

import groovy.xml.MarkupBuilder;

import javax.xml.transform.*;
import javax.xml.transform.stream.*;


def xmldir = new File("xml");
def htmldir = new File("html");

def factory = TransformerFactory.newInstance();
def xslt = factory.newTransformer(new StreamSource("doctest2html.xslt"));


xmldir.eachFileMatch(~/.*.xml/) { f ->
	(fname, fext) = f.name.tokenize(".");
	println "Found " + fname;
	
	def fhtml = new File(htmldir, fname + ".html");
	xslt.transform(new StreamSource(f), new StreamResult(fhtml));

	println "\tWrote " + fhtml.name;
}
