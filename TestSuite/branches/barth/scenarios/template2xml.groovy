/* 
 * Converts text templates containing ODF test scenarios to an XML file
 * and an HTML file
 * 
 * Requires Groovy 1.6 and Java SE 6
 *
 * 2009-03-28 Bart Hanssens, Fedict
 * For the OASIS OIC TC
 * EUPL v1.1
 */

import groovy.xml.MarkupBuilder;

import javax.xml.transform.*;
import javax.xml.transform.stream.*;



/* contact: full name and email */
def processcontact(xml, name, block) {
	(author, email) = block.tokenize(",");
	xml.author(email:email?.trim(), author?.trim());
}


/* a general description of the test case */
def processdesc(xml, name, block) {
	xml.description(block?.trim());
}


/* an input or output / reference file */
def processfile(xml, inout, name, block) {
	xml.input() {
		block.eachLine { f -> file(location:f?.trim()); }
	}
}
def processinput(xml, name, block) { processfile(xml, "input", name, block); }
def processoutput(xml, name, block) { processfile(xml, "output", name, block); }


/* scenario for reading, writing or updating */
def processio(xml, io, name, block) {
	xml.scenario(type:io) {
		block.eachLine { line -> step(line); }
	}
}
def processread(xml, name, block) { processio(xml, "read", name, block); }
def processwrite(xml, name, block) { processio(xml, "write", name, block); }
def processupdate(xml, name, block) { processio(xml, "update", name, block); }


/* element-attribute-value*/
def processeav(xml, name, block) {
	xml.eavs() {
		block.eachLine { line -> 
			(odfver, odfeav) = line.tokenize(",");
			eav(version:odfver?.trim(), eav:odfeav?.trim());
		}
	}
}


/* a specification */
def processspec(xml, name, block) {
	xml.specs() {
		block.eachLine { line -> 
			(spec, ver, secno, title, desc) = line.tokenize(",");

			if (spec =~ /(?i)odf/) {
				docspec(name:"odf", version:ver?.trim(), 
								section:secno.trim(), title?.trim());
			} else {
				otherspec(name:spec?.trim(), version:ver?.trim(), 
								section:secno?.trim(), title?.trim());
			}
		}
	}
}


/* process a template file */
def processFile(f, xml) {
	def str = f.text;

	["contact", "input", "desc", "read", "write", "update", 
												"spec", "eav"].each { block ->
		def match = str =~ "(?is)= *" + block + "[\r\n](.*?)([\r\n]= *|\$)";

		if (match.size()) {
			def content = match[0][1].trim();
			invokeMethod("process" + block, [xml, block, content].toArray());
		}
	}
}


/* "main" */

def txtdir = new File("txt");
def xmldir = new File("xml");
def htmldir = new File("html");

def factory = TransformerFactory.newInstance();
def xslt = factory.newTransformer(new StreamSource("doctest2html.xslt"));

txtdir.eachFileMatch(~/.*.txt$/) { f ->
	(fname, fext) = f.name.tokenize(".");
	println "Found " + fname;
	
	def fxml = new File(xmldir, fname + ".xml");
	def fw = new FileWriter(fxml);
	def xml = new MarkupBuilder(fw);
	
	xml.doctest(name:fname) {
		processFile(f, xml);
	}
	fw.close();
	
	println "\tWrote " + fxml.name;
	println "\tRun transformation";
	
	def fhtml = new File(htmldir, fname + ".html");
	xslt.transform(new StreamSource(fxml), 
		new StreamResult(fhtml));

	println "\tWrote " + fhtml.name;
}
