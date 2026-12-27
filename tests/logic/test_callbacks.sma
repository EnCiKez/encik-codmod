// Testy callbacków SQL i kolejki zdarzeń (czysta logika, bez natywów AMXX).
// Każdy callback może zaksięgować wynik tylko dla tej samej sesji slotu (COD_SessionIsCurrent).
// Liczba asercji i znacznik ukończenia są sprawdzane przez tests/check_assertion_count.py.

#include <cod_logic>

#define COD_TEST_COMPLETE 49374

new g_iPassed = 0;

Check(bool:condition, const name[])
{
    #pragma unused name
    assert condition;
    g_iPassed++;
}

main()
{
    // --- sesja: callback tylko dla bieżącej, połączonej i tej samej tożsamości ---
    Check(COD_SessionIsCurrent(5, 5, true, true), "sesja: zgodna i polaczona");
    Check(!COD_SessionIsCurrent(5, 6, true, true), "sesja: stary userid/sesja odrzucona");
    Check(!COD_SessionIsCurrent(0, 0, true, true), "sesja: brak sesji (0) odrzucona");
    Check(!COD_SessionIsCurrent(5, 5, false, true), "sesja: rozlaczony gracz odrzucony");
    Check(!COD_SessionIsCurrent(5, 5, true, false), "sesja: inna tozsamosc w slocie odrzucona");
    Check(!COD_SessionIsCurrent(0, 7, false, false), "sesja: po rozlaczeniu (slot wyczyszczony) callback odrzucony");
    Check(!COD_SessionIsCurrent(8, 7, true, true), "sesja: ponowne polaczenie na tym slocie, stary callback odrzucony");
    Check(COD_NextSession(1) == 2, "sesja: kolejny identyfikator = 2");
    Check(COD_NextSession(10) == 11, "sesja: kolejny identyfikator = 11");
    Check(COD_NextSession(2147483646) == 1, "sesja: zawijanie do 1 przy limicie");
    // --- kolejka zdarzeń: decyzja dla zabójstwa ---
    Check(COD_EventAction(false, true, 0, 16) == COD_EVT_DROP_NO_OWNER, "zdarzenie: zabojca rozlaczony, brak wlasciciela");
    Check(COD_EventAction(true, true, 0, 16) == COD_EVT_CREDIT, "zdarzenie: profil zaladowany, zaksiegowanie od razu");
    Check(COD_EventAction(true, false, 0, 16) == COD_EVT_QUEUE, "zdarzenie: profil w ladowaniu, kolejka");
    Check(COD_EventAction(true, false, 15, 16) == COD_EVT_QUEUE, "zdarzenie: kolejka tuz przed limitem");
    Check(COD_EventAction(true, false, 16, 16) == COD_EVT_DROP_FULL, "zdarzenie: pelna kolejka, odrzucenie jawne");
    Check(COD_EventAction(false, false, 0, 16) == COD_EVT_DROP_NO_OWNER, "zdarzenie: rozlaczony bez profilu, brak wlasciciela");
    Check(COD_EventAction(true, true, 16, 16) == COD_EVT_CREDIT, "zdarzenie: zaladowany profil ignoruje licznik kolejki");

    assert g_iPassed == 17;

    return COD_TEST_COMPLETE;
}
