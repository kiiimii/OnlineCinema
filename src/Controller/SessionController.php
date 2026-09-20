<?php

namespace App\Controller;

use App\Entity\MovieSession;
use App\Entity\Client;
use App\Repository\PlaceRepository;
use App\Repository\TicketRepository;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\HttpFoundation\Request;

class SessionController extends AbstractController
{
    #[Route('/session/{id}/seats', name: 'app_session_seats')]
    public function seats(
        MovieSession $session, 
        PlaceRepository $placeRepository,
        TicketRepository $ticketRepository
    ): Response {
        $hall = $session->getHall();

        $places = $placeRepository->findBy(
            ['hall' => $hall],
            ['row' => 'ASC', 'number' => 'ASC']
        );

        $bookedTickets = $ticketRepository->findBy([
            'session' => $session,
            'status' => ['booked', 'paid']
        ]);

        $occupiedPlaceIds = [];
        foreach ($bookedTickets as $ticket) {
            if ($ticket->getPlace()) {
                $occupiedPlaceIds[] = $ticket->getPlace()->getId();
            }
        }

        $grid = [];
        foreach ($places as $place) {
            $rowNum = $place->getRow();
            $grid[$rowNum][] = [
                'place' => $place,
                'isOccupied' => in_array($place->getId(), $occupiedPlaceIds)
            ];
        }

        return $this->render('session/seats.html.twig', [
            'session' => $session,
            'grid' => $grid,
        ]);
    }

    #[Route('/session/{id}/book', name: 'app_session_book', methods: ['POST'])]
    public function book(
    MovieSession $session,
    Request $request,
    PlaceRepository $placeRepository,
    EntityManagerInterface $entityManager
): Response {
    $client = $this->getUser();
    if (!$client) {
        $this->addFlash('error', 'Для покупки билетов необходимо войти в клиентский аккаунт.');
        return $this->redirectToRoute('app_login');
    }

    if (!$client instanceof Client) {
        $this->addFlash('error', 'Покупка билетов доступна только клиентским аккаунтам.');
        return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
    }

    $placeIdsString = $request->request->get('place_ids');
    if (!$placeIdsString) {
        $this->addFlash('error', 'Вы не выбрали ни одного места!');
        return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
    }

    $requestedPlaceIds = explode(',', $placeIdsString);

    $placeIds = [];
    foreach ($requestedPlaceIds as $placeId) {
        $place = $placeRepository->find((int)$placeId);
        if (!$place) {
            continue;
        }

        $placeIds[] = $place->getId();
    }

    if (!$placeIds) {
        $this->addFlash('error', 'Выбранные места не найдены. Обновите схему зала и попробуйте снова.');
        return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
    }

    $qrcodes = array_map(
        static fn (): string => bin2hex(random_bytes(10)),
        $placeIds
    );

    try {
        $entityManager->getConnection()->executeStatement(
            'CALL public.buy_cinema_ticket(?, ?, CAST(? AS integer[]), CAST(? AS text[]))',
            [
                $client->getId(),
                $session->getId(),
                '{' . implode(',', $placeIds) . '}',
                '{' . implode(',', $qrcodes) . '}',
            ]
        );
    } catch (\Throwable) {
        $this->addFlash('error', 'Не удалось забронировать места: одно из них уже занято. Обновите схему зала и попробуйте снова.');
        return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
    }

    $this->addFlash('success', 'Билеты успешно забронированы! Проверьте их в Личном Кабинете.');
    return $this->redirectToRoute('app_profile');
    }
}
