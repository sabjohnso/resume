# Build the resume PDF files from the org-mode source through LaTeX.
#
#   make          Build the PDF file of each resume in RESUMES.
#   make clean    Remove the files that the build makes.
#
# Emacs exports each org file to LaTeX, and latexmk makes the PDF file.
# Emacs starts with -Q, so the build does not use a personal
# configuration.

EMACS ?= emacs

RESUMES := resume resume-condensed resume-cse resume-cse-condensed
PDFS    := $(RESUMES:=.pdf)

# Each resume includes other org files, and LaTeX reads resume.sty.
# A change to one of these files makes each PDF file out of date.
SOURCES := $(wildcard *.org) resume.sty

# The extensions of the files that the build makes. LaTeX leaves the
# auxiliary files when a build fails.
BUILD_EXTENSIONS := pdf tex aux log out fls fdb_latexmk

.PHONY: all clean

all: $(PDFS)

%.pdf: %.org $(SOURCES)
	$(EMACS) --batch -Q $< --eval '$(EXPORT_TO_PDF)'

clean:
	rm -f $(foreach ext,$(BUILD_EXTENSIONS),$(RESUMES:=.$(ext)))

# The Emacs Lisp expression that exports the visited org file to PDF.
# Emacs replaces %o with the output directory and %f with the LaTeX
# file.
EXPORT_TO_PDF := (progn \
  (require (quote ox-latex)) \
  (setq org-latex-pdf-process \
        (list "latexmk -pdf -halt-on-error -output-directory=%o %f")) \
  (org-latex-export-to-pdf))
