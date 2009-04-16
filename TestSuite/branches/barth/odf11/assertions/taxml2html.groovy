/* 
 * Converts XML Test assertion files to (X)HTML
 * 
 * Requires Groovy 1.6 and Java SE 6
 *
 * 2009-04-10 Bart Hanssens, Fedict
 * For the OASIS OIC TC
 * EUPL v1.1
 */

import javax.xml.transform.*;
import javax.xml.transform.stream.*;


def xmldir = new File("xml");
def htmldir = new File("html");

def factory = TransformerFactory.newInstance();
def xslt = factory.newTransformer(new StreamSource("ta2html.xslt"));

xmldir.eachFileMatch(~/.*.xml$/) { f ->
	(fname, fext) = f.name.tokenize(".");
	println "Found " + fname;
	
	def fhtml = new File(htmldir, fname + ".html");
	xslt.transform(new StreamSource(f), new StreamResult(fhtml));

	println "\tWrote " + fhtml.name;
}
