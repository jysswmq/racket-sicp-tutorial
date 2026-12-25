#lang racket
;; 将每章和完整教程分别打包为 zip，输出到仓库根目录的 dist/ 目录。
;; 用法（在仓库任意目录）：racket scripts/package-chapters.rkt
(require file/zip
         racket/file
         racket/list
         racket/path
         racket/string)

(define script-dir
  (or (current-load-relative-directory)
      (path-only (find-system-path 'run-file))
      (current-directory)))
(define root (simplify-path (build-path script-dir 'up)))
(define tutorial-dir (build-path root "sicp-tutorial"))
(define dist-dir (build-path root "dist"))

(unless (directory-exists? dist-dir)
  (make-directory dist-dir))

(define chapters
  (sort
   (for/list ([p (in-list (directory-list tutorial-dir))]
              #:when (and (directory-exists? (build-path tutorial-dir p))
                          (regexp-match? #rx"^[0-9][0-9]-" (path->string p))))
     p)
   path<?))

(unless (pair? chapters)
  (error 'package-chapters "未在 ~a 找到章节目录" tutorial-dir))

(define (fresh-zip dst base items)
  (when (file-exists? dst)
    (delete-file dst))
  (parameterize ([current-directory base])
    (apply zip dst items)))

(for ([ch (in-list chapters)])
  (define name (path->string ch))
  (define dst (build-path dist-dir (string-append name ".zip")))
  (fresh-zip dst tutorial-dir (list ch))
  (printf "已生成 ~a\n" (path->string dst)))

(define full-items
  (append (list "README.md" "demo.rkt" "LICENSE" "sicp-tutorial/README.md")
          (for/list ([ch (in-list chapters)])
            (build-path "sicp-tutorial" ch))))

(define full-dst (build-path dist-dir "sicp-tutorial-full.zip"))
(fresh-zip full-dst root full-items)
(printf "已生成 ~a\n" (path->string full-dst))
