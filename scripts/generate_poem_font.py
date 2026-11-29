"""Build the original Poem Standard display face from its editable outlines.

Install fonttools==4.61.1 and skia-pathops==0.9.2, then run this script.
Coordinates use a 1,000-unit em with a 700-unit cap and 520-unit x-height.
The flared ends and angled cuts take their shape from Poem's banner fittings.
"""
from pathlib import Path

from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.areaPen import AreaPen
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.reverseContourPen import ReverseContourPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib.removeOverlaps import removeOverlaps


OUT = Path(__file__).resolve().parents[1] / "assets/fonts/PoemStandard.ttf"
OUTLINES = {}


def draw(char, advance, *shapes):
    OUTLINES[char] = (advance, shapes)


def stem(x, bottom=0, top=700, width=92):
    return (
        f"M{x - 20} {bottom} L{x + width + 28} {bottom} L{x + width + 17} {bottom + 27} "
        f"Q{x + width} {bottom + 53} {x + width} {bottom + 88} "
        f"V{top - 83} Q{x + width} {top - 55} {x + width + 23} {top - 12} "
        f"L{x - 14} {top} L{x - 19} {top - 24} "
        f"Q{x} {top - 52} {x} {top - 88} V{bottom + 84} "
        f"Q{x} {bottom + 38} {x - 20} {bottom + 21} Z"
    )


def rim(left, bottom, right, top):
    return (
        f"M{left} {bottom} H{right - 42} L{right} {top + 19} "
        f"L{right - 40} {top} H{left} Z"
    )


def ring(left, bottom, right, top, stroke=99):
    x = (left + right) // 2
    y = (bottom + top) // 2
    outer = (
        f"M{x + 14} {top} Q{right - 27} {top} {right - 7} {y + 94} "
        f"Q{right} {y + 55} {right} {y} Q{right} {bottom + 26} {x - 14} {bottom} "
        f"Q{left} {bottom} {left} {y - 17} Q{left} {top - 30} {x + 14} {top} Z"
    )
    inner = (
        f"!M{x + 4} {top - stroke + 21} Q{right - stroke} {top - stroke + 12} {right - stroke} {y + 4} "
        f"Q{right - stroke} {bottom + stroke - 14} {x - 2} {bottom + stroke - 19} "
        f"Q{left + stroke} {bottom + stroke - 16} {left + stroke} {y - 4} "
        f"Q{left + stroke} {top - stroke + 16} {x + 4} {top - stroke + 21} Z"
    )
    return outer, inner


def point(x, y, radius=47):
    return f"M{x} {y + radius} L{x + radius} {y} {x} {y - radius} {x - radius} {y} Z"


draw("A", 646,
     "M22 0 L38 26 Q62 51 82 105 L306 705 H386 L584 118 Q605 55 630 22 L635 0 "
     "H465 L482 28 Q496 47 481 94 L331 563 L162 103 Q144 55 160 26 L177 0 Z",
     "M163 243 L490 257 L510 187 L144 178 Z")
draw("B", 582, stem(61),
     "M106 700 H312 Q532 700 532 532 Q532 425 420 381 Q550 338 550 200 "
     "Q550 0 297 0 H106 Z",
     "!M153 631 H288 Q428 631 428 526 Q428 412 281 412 H153 Z",
     "!M153 344 H287 Q441 344 441 207 Q441 74 289 74 H153 Z")
draw("C", 614,
     "M558 643 L555 499 L531 513 Q462 624 341 634 Q139 653 138 349 "
     "Q138 54 350 65 Q466 71 549 181 L572 166 Q520 -10 336 -10 "
     "Q31 -10 31 341 Q31 708 339 708 Q469 708 558 643 Z")
draw("D", 657, stem(61),
     "M116 700 H290 Q621 700 621 364 Q621 0 273 0 H116 Z",
     "!M153 626 H265 Q504 626 504 359 Q504 75 267 75 H153 Z")
draw("E", 529, stem(61),
     "M94 700 H480 L480 559 L455 577 Q432 626 367 626 H94 Z",
     "M111 393 H357 L402 420 V288 L360 320 H111 Z",
     "M100 0 H482 L505 154 L482 138 Q434 73 363 73 H100 Z")
draw("F", 502, stem(61),
     "M94 700 H470 L470 558 L447 572 Q425 626 357 626 H94 Z",
     "M111 374 H342 L389 402 V269 L345 301 H111 Z")
draw("G", 649,
     "M581 648 L577 505 L553 519 Q478 635 342 635 Q141 638 141 344 "
     "Q141 58 340 64 Q424 65 480 114 V282 H348 L371 349 H616 L580 297 L581 75 "
     "Q487 -10 326 -10 Q30 -10 30 340 Q30 710 342 710 Q478 710 581 648 Z")
draw("H", 666, stem(61), stem(514),
     "M118 376 L545 402 V327 L118 305 Z")
draw("I", 282, stem(94),
     "M48 700 H231 L203 641 H80 Z", "M48 0 H235 L205 59 H83 Z")
draw("J", 399,
     "M222 700 H369 L345 670 Q328 640 328 600 V208 Q328 -11 159 -11 "
     "Q60 -11 27 70 L61 100 Q104 57 150 62 Q232 69 232 213 V588 "
     "Q232 653 209 675 Z")
draw("K", 616, stem(61),
     "M179 332 L444 622 L448 668 L428 700 H598 L589 676 L541 651 L227 322 Z",
     "M179 339 L244 414 L550 75 L607 16 L605 0 H427 L448 30 L424 74 Z")
draw("L", 504, stem(61),
     "M100 0 H457 L478 156 L456 138 Q413 73 350 73 H100 Z")
draw("M", 810,
     "M30 0 L60 27 Q78 58 83 120 L112 600 Q116 654 84 679 L87 700 H242 L414 237 "
     "L578 700 H730 L708 664 Q697 636 700 585 L734 104 Q738 53 768 19 L768 0 H606 "
     "L629 33 Q642 69 638 113 L613 558 L422 49 L380 34 L185 542 "
     "L161 117 Q156 67 185 28 L186 0 Z")
draw("N", 664,
     "M35 0 L56 35 Q74 59 74 113 V590 Q74 641 35 677 L35 700 H156 L520 175 "
     "V589 Q520 650 483 678 L486 700 H630 L615 671 Q599 646 599 589 V0 L531 0 "
     "L152 538 V109 Q152 55 179 27 L189 0 Z")
draw("O", 695, *ring(36, -10, 659, 710, 108))
draw("P", 562, stem(61),
     "M115 700 H309 Q530 700 530 507 Q530 302 289 302 H115 Z",
     "!M153 630 H287 Q424 630 424 509 Q424 374 285 374 H153 Z")
draw("Q", 701, *ring(36, -10, 659, 710, 108),
     "M363 158 L420 163 Q501 49 704 -29 L664 -115 Q503 -95 378 89 Z")
draw("R", 604, stem(61),
     "M114 700 H304 Q524 700 524 514 Q524 331 285 331 H114 Z",
     "!M153 630 H285 Q418 630 418 515 Q418 401 278 401 H153 Z",
     "M280 360 L379 370 L531 77 L593 22 L589 0 H437 L435 51 Z")
draw("S", 545,
     "M486 654 L480 508 L453 526 Q398 639 287 639 Q174 639 165 551 "
     "Q154 480 272 428 L341 398 Q506 332 508 199 Q512 5 284 -10 "
     "Q132 -14 47 55 L48 210 L75 193 Q132 60 266 64 Q402 63 406 167 "
     "Q410 250 288 306 L210 339 Q58 402 64 537 Q68 707 279 710 Q406 710 486 654 Z")
draw("T", 604, stem(256),
     "M30 700 H573 L571 548 L542 568 Q522 625 459 625 H142 Q83 625 55 570 L30 550 Z",
     "M221 0 H388 L365 48 H245 Z")
draw("U", 661,
     "M35 700 H193 L176 672 Q159 645 159 594 V237 Q159 66 323 66 "
     "Q496 66 496 241 V592 Q496 652 466 673 L467 700 H621 L610 676 "
     "Q586 648 586 593 V244 Q586 -10 321 -10 Q57 -10 57 232 V596 "
     "Q57 650 35 675 Z")
draw("V", 638,
     "M17 700 H179 L161 669 Q150 642 170 587 L331 131 L488 579 Q509 639 488 674 "
     "L473 700 H622 L604 674 Q583 649 564 591 L362 0 H282 L67 592 Q53 645 17 675 Z")
draw("W", 874,
     "M15 700 H171 L158 671 Q146 640 160 590 L279 146 L400 645 L484 675 "
     "L614 151 L737 580 Q753 636 734 668 L713 700 H861 L847 673 "
     "Q829 646 813 588 L641 0 H555 L438 494 L307 0 H218 L61 584 "
     "Q46 648 15 675 Z")
draw("X", 621,
     "M26 700 H192 L190 665 L552 65 L593 21 L593 0 H420 L434 31 L76 627 L26 679 Z",
     "M447 700 H600 L594 680 L548 644 L137 53 L145 24 L163 0 H20 L24 26 L68 64 L478 657 Z")
draw("Y", 601, stem(250, 0, 349),
     "M23 700 H185 L169 669 L327 376 L476 634 L463 669 L438 700 H580 L576 674 L539 640 "
     "L347 306 H253 L70 638 L23 675 Z")
draw("Z", 561,
     "M53 700 H523 L520 634 L174 76 H390 Q448 76 510 148 L533 161 L512 0 H37 "
     "L39 62 L389 624 H178 Q107 624 80 573 L53 552 Z")

draw("a", 487,
     "M66 468 Q144 531 257 531 Q423 531 423 360 V95 Q423 52 453 24 L455 0 "
     "H343 L336 47 Q274 -9 193 -9 Q42 -9 37 128 Q31 274 337 309 V360 "
     "Q337 461 245 461 Q166 461 88 409 Z",
     "!M337 252 Q123 221 129 135 Q131 56 208 58 Q284 60 337 125 Z")
draw("b", 519, stem(58, 0, 730, 86),
     "M124 452 Q195 530 292 530 Q483 530 483 267 Q483 -10 283 -10 "
     "Q190 -10 118 66 Z",
     "!M144 399 Q199 461 273 461 Q387 461 387 261 Q387 59 270 59 "
     "Q199 59 144 120 Z")
draw("c", 445,
     "M395 471 L390 361 L363 378 Q314 461 233 461 Q127 461 127 261 "
     "Q127 60 246 60 Q329 60 394 136 L419 115 Q365 -10 232 -10 "
     "Q32 -10 32 254 Q32 529 237 529 Q324 529 395 471 Z")
draw("d", 524, stem(380, 0, 734, 86),
     "M401 447 V75 Q321 -10 220 -10 Q34 -10 34 248 Q34 529 238 529 Q325 529 401 447 Z",
     "!M380 397 Q329 460 248 460 Q130 460 130 259 Q130 60 243 60 Q322 60 380 133 Z")
draw("e", 471,
     "M32 251 Q32 528 241 528 Q427 528 435 291 L123 256 Q123 59 245 59 "
     "Q336 59 409 134 L435 113 Q375 -10 231 -10 Q32 -10 32 251 Z",
     "!M127 317 L347 342 Q336 464 245 464 Q150 465 127 317 Z")
draw("f", 330, stem(91, 0, 635, 88),
     "M91 534 Q86 746 255 746 Q307 746 341 719 L336 624 L315 637 "
     "Q291 682 251 682 Q179 682 179 549 V475 H91 Z",
     "M25 514 H303 L279 446 H25 Z")
draw("g", 513,
     "M242 529 Q436 529 437 361 Q437 195 244 195 Q49 195 49 358 Q49 529 242 529 Z",
     "!M240 466 Q138 466 138 358 Q138 257 244 257 Q349 257 349 360 Q349 466 240 466 Z",
     "M354 471 L482 538 L487 458 L404 427 Z",
     "M130 218 L187 218 Q115 168 134 125 Q155 106 271 105 Q482 105 482 -46 "
     "Q482 -216 241 -216 Q31 -216 31 -74 Q31 17 136 64 L172 37 "
     "Q112 -4 112 -69 Q112 -151 245 -151 Q399 -151 399 -59 Q399 13 243 14 "
     "Q64 14 61 108 Q60 168 130 218 Z")
draw("h", 527, stem(57, 0, 734, 87),
     "M129 446 Q211 529 311 529 Q465 529 465 356 V85 Q465 49 489 22 "
     "L494 0 H348 L354 22 Q377 48 377 85 V350 Q377 454 291 454 "
     "Q217 454 144 387 Z")
draw("i", 246, stem(75, 0, 526, 87), point(116, 657, 58))
draw("j", 246, point(116, 657, 58),
     "M56 516 L162 526 V-72 Q162 -220 48 -220 Q8 -220 -23 -190 L-6 -149 "
     "Q14 -155 35 -151 Q75 -143 75 -63 V420 Q75 473 56 493 Z")
draw("k", 481, stem(57, 0, 734, 87),
     "M149 270 L319 458 L314 489 L299 521 H450 L446 497 L401 464 L208 268 Z",
     "M145 263 L206 325 L422 58 L472 24 L472 0 H324 L332 28 L313 63 Z")
draw("l", 244, stem(75, 0, 734, 87))
draw("m", 754, stem(57, 0, 526, 86),
     "M131 445 Q212 530 296 530 Q405 530 420 410 L425 85 Q425 48 448 24 L454 0 "
     "H317 L319 22 Q337 51 337 85 V358 Q337 456 269 456 Q206 456 143 385 Z",
     "M399 443 Q491 530 572 530 Q708 530 708 364 V84 Q708 48 731 21 L735 0 "
     "H599 L601 22 Q620 51 620 84 V357 Q620 455 547 455 Q479 455 418 387 Z")
draw("n", 527, stem(57, 0, 526, 87),
     "M128 447 Q208 529 312 529 Q465 529 465 354 V86 Q465 50 491 22 "
     "L494 0 H349 L354 23 Q377 48 377 86 V350 Q377 454 291 454 "
     "Q214 454 144 386 Z")
draw("o", 505, *ring(31, -10, 473, 530, 94))
draw("p", 521, stem(57, -213, 526, 87),
     "M119 451 Q193 530 293 530 Q484 530 484 262 Q484 -10 286 -10 Q187 -10 119 62 Z",
     "!M144 396 Q202 461 275 461 Q388 461 388 261 Q388 59 270 59 Q204 59 144 122 Z")
draw("q", 519, stem(376, -213, 523, 87),
     "M394 448 V70 Q316 -10 220 -10 Q34 -10 34 253 Q34 530 235 530 Q322 530 394 448 Z",
     "!M376 400 Q325 461 245 461 Q129 461 129 259 Q129 60 242 60 Q315 60 376 134 Z")
draw("r", 374, stem(57, 0, 526, 87),
     "M131 424 Q195 530 277 530 Q320 530 349 509 L345 386 L323 398 "
     "Q300 445 254 445 Q196 445 143 360 Z")
draw("s", 423,
     "M367 485 L363 376 L340 388 Q289 465 218 465 Q131 465 127 405 "
     "Q121 351 212 310 L263 286 Q388 230 388 137 Q389 -9 212 -10 "
     "Q111 -10 45 39 L42 156 L66 140 Q125 55 206 55 Q300 55 302 119 "
     "Q306 169 212 211 L156 236 Q42 289 43 387 Q43 530 218 530 Q310 530 367 485 Z")
draw("t", 353,
     "M93 572 L179 633 V161 Q179 66 246 66 Q286 66 321 93 L337 58 "
     "Q289 -10 216 -10 Q91 -10 91 146 Z",
     "M28 516 H328 L306 450 H28 Z")
draw("u", 525, stem(377, 0, 526, 87),
     "M35 520 H170 L158 495 Q149 463 149 431 V166 Q149 65 231 65 "
     "Q306 65 382 140 L392 77 Q306 -10 211 -10 Q60 -10 60 162 V430 "
     "Q60 483 35 500 Z")
draw("v", 480,
     "M18 520 H156 L141 489 Q134 466 149 427 L254 107 L364 421 Q377 462 357 492 "
     "L342 520 H468 L459 496 Q442 472 427 428 L274 0 H205 L56 428 Q44 468 18 496 Z")
draw("w", 686,
     "M17 520 H153 L141 493 Q131 467 147 419 L228 112 L310 476 L377 501 L477 107 "
     "L571 427 Q586 474 561 497 L547 520 H669 L661 496 Q644 474 632 429 L502 0 H430 "
     "L341 349 L253 0 H184 L53 421 Q38 473 17 497 Z")
draw("x", 482,
     "M30 520 H163 L151 493 L420 58 L467 23 L467 0 H323 L334 30 L68 468 L30 498 Z",
     "M327 520 H455 L451 499 L401 465 L124 54 L130 25 L148 0 H18 L22 23 L67 59 L353 480 Z")
draw("y", 482,
     "M18 520 H153 L141 493 Q134 471 149 429 L255 111 L368 433 Q380 473 360 497 "
     "L344 520 H466 L455 497 Q437 470 423 423 L246 -72 Q188 -220 80 -220 "
     "Q47 -220 22 -206 L28 -130 L49 -140 Q117 -169 171 -56 L201 16 L56 429 "
     "Q44 471 18 498 Z")
draw("z", 427,
     "M46 520 H389 L386 462 L146 67 H302 Q348 67 387 126 L408 142 L395 0 H32 L34 59 "
     "L276 455 H147 Q94 455 67 406 L46 391 Z")

draw("0", 546, *ring(38, -10, 508, 710, 99))
draw("1", 420, stem(190, 0, 700),
     "M58 560 L61 624 L190 700 H253 L251 623 Z", "M101 0 H361 L338 58 H129 Z")
draw("2", 544,
     "M54 635 Q146 710 268 710 Q480 710 486 524 Q492 394 343 264 L149 78 H382 "
     "Q448 78 486 144 L509 155 L493 0 H39 L41 62 L270 302 Q383 423 381 517 "
     "Q379 635 259 635 Q158 635 79 543 L57 523 Z")
draw("3", 534,
     "M59 645 Q139 710 261 710 Q471 710 477 548 Q480 445 374 391 Q497 355 500 215 "
     "Q502 -11 252 -11 Q116 -11 49 61 L55 172 L78 155 Q143 62 248 62 "
     "Q396 62 396 205 Q396 345 194 342 L202 409 Q375 416 375 536 Q375 637 259 637 "
     "Q163 637 86 551 L59 535 Z")
draw("4", 552, stem(343, 0, 683),
     "M30 161 L31 224 L325 700 H412 L147 230 H512 L509 161 Z")
draw("5", 530,
     "M100 700 H474 L460 617 H172 L150 414 Q205 439 274 439 Q492 439 492 229 "
     "Q492 -10 252 -10 Q113 -10 43 62 L50 161 L75 144 Q140 63 248 63 "
     "Q387 63 387 217 Q387 365 255 365 Q168 365 100 314 L64 331 Z")
draw("6", 548,
     "M462 651 L459 547 L436 560 Q369 635 285 635 Q147 635 139 375 "
     "Q211 453 310 453 Q512 453 512 231 Q512 -10 283 -10 Q35 -10 35 321 "
     "Q35 710 285 710 Q396 710 462 651 Z",
     "!M137 309 Q145 59 282 59 Q409 59 409 225 Q409 386 290 386 Q206 386 137 309 Z")
draw("7", 518,
     "M38 700 H490 L488 639 Q350 390 248 0 H124 Q230 378 398 623 H165 "
     "Q89 623 64 561 L38 543 Z")
draw("8", 544,
     "M268 710 Q491 710 493 546 Q495 434 389 375 Q505 312 507 195 "
     "Q508 -10 271 -10 Q34 -10 36 191 Q37 318 159 382 Q57 439 56 544 Q55 710 268 710 Z",
     "!M274 638 Q154 638 156 546 Q158 471 287 411 Q396 464 395 542 Q395 638 274 638 Z",
     "!M250 342 Q138 284 138 194 Q138 61 271 61 Q402 61 403 187 Q405 270 250 342 Z")
draw("9", 548,
     "M82 53 L84 162 L106 149 Q173 65 258 65 Q397 65 408 327 "
     "Q341 251 241 251 Q36 251 36 474 Q36 710 267 710 Q512 710 512 386 "
     "Q512 -10 260 -10 Q153 -10 82 53 Z",
     "!M411 397 Q402 641 266 641 Q139 641 139 477 Q139 319 259 319 Q342 319 411 397 Z")

draw(" ", 234)
draw(".", 206, point(103, 48, 55))
draw(",", 206, "M44 74 L102 118 L162 56 Q132 -53 69 -97 L35 -71 Q62 -4 66 25 Z")
draw(":", 206, point(103, 65), point(103, 387))
draw(";", 206, point(103, 387), OUTLINES[","][1][0])
draw("!", 229, point(114, 48, 55), "M54 700 H175 L151 220 L114 177 L78 220 Z")
draw("?", 471, point(217, 48, 53),
     "M38 644 Q119 710 240 710 Q429 710 433 554 Q436 468 333 386 Q257 327 256 224 "
     "L221 180 L176 222 Q174 363 263 427 Q338 492 337 551 Q337 639 237 639 "
     "Q142 639 68 550 L41 530 Z")
draw("'", 186, "M48 699 L94 737 L143 695 L122 499 L76 472 Z")
draw("’", 186, "M37 670 L92 724 L152 673 Q130 564 71 520 L40 548 L67 622 Z")
draw("‘", 186, "M149 566 L94 512 L34 563 Q56 672 115 716 L146 688 L119 614 Z")
draw('"', 322, OUTLINES["'"][1][0], "M185 699 L230 737 L279 695 L258 499 L213 472 Z")
draw("“", 320, OUTLINES["‘"][1][0], "M285 566 L230 512 L170 563 Q192 672 251 716 L282 688 L255 614 Z")
draw("”", 320, OUTLINES["’"][1][0], "M173 670 L228 724 L288 673 Q266 564 207 520 L176 548 L203 622 Z")
draw("-", 319, rim(39, 227, 277, 294))
draw("–", 497, rim(37, 227, 460, 294))
draw("—", 822, rim(37, 227, 785, 294))
draw("_", 492, "M20 -139 H472 V-82 H20 Z")
draw("·", 227, point(113, 277, 48))
draw("•", 293, point(146, 277, 76))
draw("…", 540, point(71, 47), point(270, 47), point(469, 47))
draw("/", 385, "M35 -97 L286 735 H348 L96 -97 Z")
draw("\\", 385, "M37 735 H99 L350 -97 H289 Z")
draw("(", 307, "M254 756 L273 717 Q151 552 151 319 Q151 84 273 -76 L252 -119 "
     "Q59 38 59 319 Q59 597 254 756 Z")
draw(")", 307, "M53 756 L34 717 Q156 552 156 319 Q156 84 34 -76 L55 -119 "
     "Q248 38 248 319 Q248 597 53 756 Z")
draw("[", 280, "M71 754 H248 V693 H153 V-58 H248 V-119 H71 Z")
draw("]", 280, "M209 754 H32 V693 H127 V-58 H32 V-119 H209 Z")
draw("{", 319, "M278 759 V700 Q189 697 189 597 V435 Q189 349 113 315 Q189 281 189 197 V36 "
     "Q189 -61 278 -65 V-124 Q110 -124 110 32 V195 Q110 282 32 282 V348 "
     "Q110 348 110 437 V601 Q110 759 278 759 Z")
draw("}", 319, "M41 759 V700 Q130 697 130 597 V435 Q130 349 206 315 Q130 281 130 197 V36 "
     "Q130 -61 41 -65 V-124 Q209 -124 209 32 V195 Q209 282 287 282 V348 "
     "Q209 348 209 437 V601 Q209 759 41 759 Z")
draw("+", 523, "M55 286 H227 V459 H295 V286 H468 V219 H295 V44 H227 V219 H55 Z")
draw("=", 523, "M55 290 H468 V355 H55 Z", "M55 134 H468 V199 H55 Z")
draw("<", 480, "M413 486 V404 L142 259 L413 113 V34 L50 220 V298 Z")
draw(">", 480, "M67 486 V404 L338 259 L67 113 V34 L430 220 V298 Z")
draw("×", 523, "M89 393 L136 442 L437 110 L388 64 Z", "M87 110 L388 442 L436 395 L134 65 Z")
draw("−", 523, "M55 219 H468 V286 H55 Z")
draw("→", 744, "M38 294 H554 L419 359 L470 408 L684 264 L470 119 L419 170 L554 234 H38 Z")
draw("←", 744, "M706 234 H235 L325 170 L274 119 L60 264 L274 408 L325 359 L190 294 H706 Z")
draw("↑", 495, "M215 36 V451 L96 345 L46 395 L248 585 L449 395 L398 345 L279 451 V36 Z")
draw("↓", 495, "M215 585 V171 L96 277 L46 226 L248 36 L449 226 L398 277 L279 171 V585 Z")
draw("%", 752, *ring(31, 342, 309, 705, 63), *ring(448, 0, 721, 365, 63),
     "M145 -35 L551 735 H622 L216 -35 Z")
draw("&", 629,
     "M530 0 L327 213 Q123 430 117 539 Q109 710 281 710 Q442 710 442 560 Q444 438 260 347 "
     "Q132 279 132 186 Q132 65 262 65 Q410 65 466 252 L442 284 H594 L560 238 Q488 -10 253 -10 "
     "Q35 -10 35 180 Q35 324 208 406 Q353 480 353 559 Q353 644 280 644 "
     "Q206 644 208 551 Q211 464 398 275 L609 37 L614 0 Z")
draw("#", 622, "M109 0 L226 686 H296 L179 0 Z", "M332 0 L449 686 H519 L402 0 Z",
     "M65 215 H566 V282 H65 Z", "M96 427 H597 V494 H96 Z")
draw("@", 848,
     "M765 585 Q815 499 815 371 Q815 113 634 113 Q542 113 527 181 Q482 119 406 119 "
     "Q264 119 264 301 Q264 504 431 504 Q501 504 541 462 L555 497 H625 L598 235 "
     "Q594 180 638 180 Q735 180 735 372 Q735 656 430 656 Q114 656 114 316 "
     "Q114 -3 427 -3 Q563 -3 678 70 L713 15 Q597 -76 419 -76 Q30 -76 30 310 "
     "Q30 730 430 730 Q659 730 765 585 Z",
     "!M529 382 Q493 436 443 436 Q347 436 347 299 Q347 186 422 186 Q481 186 518 253 Z")
draw("$", 545, *OUTLINES["S"][1], "M241 725 L304 755 V-37 L241 -66 Z")
draw("*", 437, "M182 466 L180 570 L83 535 L56 608 L158 639 L95 723 L156 769 L219 676 "
     "L280 769 L342 723 L279 639 L381 608 L354 535 L257 570 L255 466 Z")
draw("^", 497, "M28 490 L208 730 H285 L469 490 H373 L247 655 L122 490 Z")
draw("`", 260, "M33 734 H127 L220 616 H148 Z")
draw("|", 241, "M88 -121 H153 V751 H88 Z")
draw("~", 526, "M50 256 Q131 392 251 321 Q371 252 448 338 L484 295 Q399 165 286 232 "
     "Q169 299 88 220 Z")
draw("✓", 586, "M38 301 L101 365 L234 207 L495 547 L548 516 L235 80 Z")
draw("◆", 500, point(250, 285, 194))

ACCENTS = {
    "acute": "M-35 0 L69 123 H156 L33 0 Z",
    "grave": "M-148 123 H-60 L35 0 H-35 Z",
    "circumflex": "M-144 0 L-40 122 H39 L145 0 H76 L-1 65 L-77 0 Z",
    "diaeresis": point(-87, 55, 46) + " " + point(86, 55, 46),
    "tilde": "M-148 49 Q-86 150 2 96 Q85 47 124 115 L153 91 Q111 0 22 33 Q-75 75 -115 24 Z",
    "ring": " ".join(shape for shape in ring(-72, 0, 72, 134, 36)),
    "cedilla": "M-3 0 H56 L21 -63 Q100 -71 87 -139 Q74 -200 -17 -190 L-73 -170 L-60 -134 Q9 -160 23 -130 Q41 -105 -35 -93 Z",
}

ACCENTED = {
    "acute": "ÁĆÉÍĹŃÓŔŚÚÝŹáćéíĺńóŕśúýź",
    "grave": "ÀÈÌÒÙàèìòù",
    "circumflex": "ÂÊÎÔÛâêîôû",
    "diaeresis": "ÄËÏÖÜŸäëïöüÿ",
    "tilde": "ÃÑÕãñõ",
    "ring": "Åå",
    "cedilla": "ÇŞçş",
}


def add_shape(pen, drawing, transform=(1, 0, 0, 1, 0, 0)):
    for index, outline in enumerate(drawing.split("!")):
        if not outline:
            continue
        recording = RecordingPen()
        parse_path(outline, recording)
        area = AreaPen()
        recording.replay(area)
        dest = TransformPen(pen, transform)
        if (area.value > 0) != (index > 0):
            dest = ReverseContourPen(dest)
        recording.replay(dest)


def accented_glyphs():
    from unicodedata import normalize

    for accent, characters in ACCENTED.items():
        for char in characters:
            base = normalize("NFD", char)[0]
            advance, outlines = OUTLINES[base]
            if base == "i":
                outlines = outlines[:1]
            mark = ACCENTS[accent]
            y = -2 if accent == "cedilla" else (738 if base.isupper() else 573)
            yield char, advance, outlines, mark, (1, 0, 0, 1, advance // 2, y)


def glyph_name(char):
    return f"uni{ord(char):04X}"


def build():
    glyphs = {}
    metrics = {}
    cmap = {}

    def save(name, advance, shapes):
        pen = TTGlyphPen(None)
        for shape, transform in shapes:
            add_shape(pen, shape, transform)
        glyph = pen.glyph()
        glyph.recalcBounds(None)
        glyphs[name] = glyph
        metrics[name] = (advance, getattr(glyph, "xMin", 0))

    identity = (1, 0, 0, 1, 0, 0)
    save(".notdef", 610, [("M55 0 V700 H555 V0 Z", identity), ("!M128 80 H482 V620 H128 Z", identity)])
    drawings = {}
    for char, (advance, shapes) in OUTLINES.items():
        drawings[char] = advance, [(shape, identity) for shape in shapes]
    for char, advance, shapes, mark, transform in accented_glyphs():
        drawings[char] = advance, [(shape, identity) for shape in shapes] + [(mark, transform)]

    small_caps = []
    for char, (advance, shapes) in drawings.items():
        name = glyph_name(char)
        save(name, advance, shapes)
        cmap[ord(char)] = name
        if char.islower() and char.upper() in drawings:
            cap_advance, cap_shapes = drawings[char.upper()]
            alternate = f"{name}.sc"
            reduced = [
                (shape, (.83, 0, 0, .79, round(x * .83) + 10, round(y * .79)))
                for shape, (_, _, _, _, x, y) in cap_shapes
            ]
            save(alternate, round(cap_advance * .83) + 22, reduced)
            small_caps.append(f"sub {name} by {alternate};")

    for char, equivalent in {"\u00a0": " ", "\u202f": " ", "‐": "-", "‑": "-"}.items():
        cmap[ord(char)] = cmap[ord(equivalent)]

    builder = FontBuilder(1000, isTTF=True)
    builder.setupGlyphOrder(list(glyphs))
    builder.setupCharacterMap(cmap)
    builder.setupGlyf(glyphs)
    builder.setupHorizontalMetrics(metrics)
    builder.setupHorizontalHeader(ascent=880, descent=-225)
    builder.setupNameTable({
        "familyName": "Poem Standard",
        "styleName": "Regular",
        "uniqueFontIdentifier": "Poem Standard 1.000",
        "fullName": "Poem Standard",
        "psName": "PoemStandard-Regular",
        "version": "Version 1.000",
        "copyright": "Poem contributors",
    })
    builder.setupOS2(
        sTypoAscender=880, sTypoDescender=-225, sTypoLineGap=0,
        usWinAscent=880, usWinDescent=225, sCapHeight=700, sxHeight=520,
        version=4, usWeightClass=500, fsSelection=192,
    )
    builder.setupPost()
    pairs = {
        "AV": -52, "AW": -35, "AY": -56, "AT": -48, "FA": -40, "Fa": -30,
        "LT": -55, "LV": -44, "LY": -58, "PA": -42, "PO": -14, "RA": -10,
        "TA": -55, "Ta": -48, "Te": -54, "To": -57, "Tu": -36, "Ty": -34,
        "VA": -50, "Va": -30, "Ve": -28, "Vo": -35, "WA": -30, "Wo": -22,
        "YA": -51, "Ya": -45, "Ye": -46, "Yo": -49,
        "rv": -12, "r.": -41, "r,": -41, "v.": -32, "y.": -31,
    }
    feature = "\n".join(
        f"pos {glyph_name(first)} {glyph_name(second)} {value};"
        for (first, second), value in pairs.items()
    )
    substitutions = "\n".join(small_caps)
    addOpenTypeFeaturesFromString(
        builder.font, f"feature kern {{\n{feature}\n}} kern;\nfeature smcp {{\n{substitutions}\n}} smcp;"
    )
    removeOverlaps(builder.font)
    builder.font.recalcTimestamp = False
    builder.font["head"].created = builder.font["head"].modified = 3786912000
    builder.save(OUT)


if __name__ == "__main__":
    build()
