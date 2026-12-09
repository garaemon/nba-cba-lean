from convert_cba_to_markdown import is_page_header, restructure_markdown


def test_should_detect_odd_page_header() -> None:
    assert is_page_header("Article VII 131")


def test_should_detect_even_page_header() -> None:
    assert is_page_header("132 Article VII")


def test_should_detect_exhibit_page_header() -> None:
    assert is_page_header("Exhibit I-2 I-2-3")


def test_should_detect_table_of_contents_page_header() -> None:
    assert is_page_header("xiv Table of Contents")


def test_should_detect_page_header_with_double_space() -> None:
    assert is_page_header("12  Article XXIII")


def test_should_not_detect_body_line_as_page_header() -> None:
    assert not is_page_header("Article VII, Section 2(b).")


def test_should_join_lines_across_page_break() -> None:
    raw_text = "ARTICLE I\nDEFINITIONS\nfirst half of\n\nArticle I 5\nsecond half\n"
    assert "first half of\nsecond half" in restructure_markdown(raw_text)


def test_should_convert_article_to_heading() -> None:
    raw_text = (
        "ARTICLE V\nCOMPENSATION AND EXPENSES\nIN CONNECTION WITH MILITARY DUTY\nbody\n"
    )
    assert (
        "# ARTICLE V: COMPENSATION AND EXPENSES IN CONNECTION WITH MILITARY DUTY\n"
        in (restructure_markdown(raw_text))
    )


def test_should_convert_exhibit_to_heading() -> None:
    raw_text = "ARTICLE I\nDEFINITIONS\nbody\nEXHIBIT G\nOFFER SHEET\nbody\n"
    assert "# EXHIBIT G: OFFER SHEET\n" in restructure_markdown(raw_text)


def test_should_convert_wrapped_section_to_heading() -> None:
    raw_text = (
        "ARTICLE XXXIX\nTERM\n"
        "Section 7. Mutual Right of Termination -- League Financial\nResults.\nbody\n"
    )
    assert (
        "## Section 7. Mutual Right of Termination -- League Financial Results.\n"
        in (restructure_markdown(raw_text))
    )


def test_should_not_convert_sentence_starting_with_section() -> None:
    raw_text = (
        "ARTICLE XXXI\nGRIEVANCE\n"
        "Section 12. If in connection with such disputes, there is any conflict between\n"
        "the procedures set forth in this Section 10.\n"
    )
    assert "## Section 12." not in restructure_markdown(raw_text)


def test_should_not_convert_table_of_contents_entries() -> None:
    raw_text = "Section 1. Definitions .......... 1\nARTICLE I\nDEFINITIONS\n"
    assert "## Section 1." not in restructure_markdown(raw_text)


def test_should_convert_exhibit_with_blank_line_before_title() -> None:
    raw_text = "ARTICLE I\nDEFINITIONS\nbody\nEXHIBIT G\n\nOFFER SHEET\nbody\n"
    assert "# EXHIBIT G: OFFER SHEET\n" in restructure_markdown(raw_text)


def test_should_convert_section_with_parenthesized_letter_to_heading() -> None:
    raw_text = "ARTICLE IV\nBENEFITS\nSection 2. Player 401(k) Benefits.\nbody\n"
    assert "## Section 2. Player 401(k) Benefits.\n" in restructure_markdown(raw_text)
