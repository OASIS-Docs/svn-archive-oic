/**
 * Package all test scenarios and documents and store them in one big zip
 * minus the .svn directories
 *
 * Requires Groovy 1.6 and Java SE 6
 *
 * 2009-04-20 Bart Hanssens, Fedict
 * For the OASIS OIC TC
 * EUPL v1.1
 */

import java.util.zip.*;

class RepoFilter implements FileFilter {
	// allowed files, by extension
	def fexts = [".htm", ".html", ".xml", ".css", ".js", ".txt",
					".odp", ".ods", ".odt", ".otp", ".ots", ".ott",
					".odg", ".otg", ".off", ".odm", ".oth",
					".jpg", ".jpeg", ".gif", ".png"];
			
	boolean accept (File f) {
		def fname = f.toString().toLowerCase();
		
		// skip hidden files and forget about dirs
		if (f.isHidden() || f.isDirectory())  {
			return false;
		}
		// ignore svn stuff
		if (fname.contains(".svn")) {
			return false;
		}
		if (fexts.any { ext -> fname.endsWith(ext) }) {
			return true;
		}
		return false;
	}
}

/* add a directory and its files to a zip, excluding hidden .svn subdir */
def addZipDir(zip, dir) {
	def filter = new RepoFilter();
	
	dir.eachFileRecurse { f ->
		if (filter.accept(f)) {
			def len = 0;
			def buf = new byte[32 * 1024];		
			def fin = new BufferedInputStream(new FileInputStream(f));
			
			zip.putNextEntry(new ZipEntry(f.toString()));
		
			while ((len = fin.read(buf)) > 0) {
				zip.write(buf, 0, len);
			}
			zip.closeEntry();
			println "Added " + f;
		} else {
//			println "Skipping " + f;
		}
	}
}


/* "main" */

def odfver = ["odf11", "odf12"];

odfver.each { ver ->
	def docdir = new File(ver, "documents");
	def assertdir = new File(ver, "assertions");
	def scenariodir = new File(ver, "scenarios");
	def resultdir = new File(ver, "results");

	// (over)write zip into current directory
	def today = new Date().format("yyyy-MM-dd");
	def zip = new File("svn-" + ver + "-testsuite-" + today + ".zip");
	println "Writing " + zip;

	def zipout = new ZipOutputStream(
				new BufferedOutputStream(new FileOutputStream(zip)));
	addZipDir(zipout, docdir);
	addZipDir(zipout, assertdir);
	addZipDir(zipout, scenariodir);
	addZipDir(zipout, resultdir);
	zipout.close();
}