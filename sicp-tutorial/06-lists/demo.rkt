#lang sicp
;; 06 序对、表与树 —— 演示程序：播放列表管理器
;; 场景：用（歌名 . 秒数）序对组成播放列表，做查询、统计和拼接。

(define (show label value)
  (display label) (display ": ") (write value) (newline))

;; ---------- 1. 序对：一首歌就是（歌名 . 秒数） ----------
(define intro (cons "Intro" 45))
(show "intro" intro)                ; ("Intro" . 45)
(show "歌名 car" (car intro))       ; "Intro"
(show "秒数 cdr" (cdr intro))       ; 45

;; ---------- 2. 播放列表：序对组成的表 ----------
(define playlist
  (list (cons "Intro" 45)
        (cons "Sunrise" 180)
        (cons "Finale" 95)))

(show "整张列表" playlist)
(show "有几首" (length playlist))                      ; 3
(show "第一首" (car playlist))                         ; ("Intro" . 45)
(show "第二首" (cadr playlist))                        ; ("Sunrise" . 180)
(show "第三首" (list-ref playlist 2))                  ; ("Finale" . 95)
(show "去掉前一首" (list-tail playlist 1))             ; (("Sunrise" . 180) ("Finale" . 95))
(show "倒序" (reverse playlist))
(show "按歌名查 Sunrise" (assoc "Sunrise" playlist))   ; ("Sunrise" . 180)
(show "按歌名查 Outro" (assoc "Outro" playlist))       ; #f

;; ---------- 3. 递归遍历：算总时长 ----------
(define (total-seconds lst)
  (if (null? lst)
      0
      (+ (cdr (car lst)) (total-seconds (cdr lst)))))
(show "总秒数" (total-seconds playlist))               ; 320

;; ---------- 4. 拼接：追加一首 Bonus ----------
(define extended (append playlist (list (cons "Bonus" 60))))
(show "追加后" extended)
(show "追加后长度" (length extended))                  ; 4

;; ---------- 5. 嵌套结构：专辑里的两张碟 ----------
(define album (list (list "disc1" "Intro" "Sunrise")
                    (list "disc2" "Finale" "Bonus")))
(show "album" album)
(show "第一张碟" (car album))                          ; ("disc1" "Intro" "Sunrise")
(show "第一张碟的第 2 首歌" (cadr (car album)))         ; "Intro"
(show "第二张碟" (cadr album))                         ; ("disc2" "Finale" "Bonus")
(show "第二张碟的第 3 首歌" (caddr (cadr album)))       ; "Bonus"
