<?php

namespace App\Controller;

use App\Entity\MovieSession;
use App\Repository\PlaceRepository;
use App\Repository\TicketRepository;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;
use App\Entity\Orders;
use App\Entity\Ticket;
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
    EntityManagerInterface $entityManager,
    TicketRepository $ticketRepository
): Response {
    $client = $this->getUser();
    if (!$client) {
        $this->addFlash('error', 'Для покупки билетов необходимо войти в аккаунт!');
        return $this->redirectToRoute('app_login');
    }

    $placeIdsString = $request->request->get('place_ids');
    if (!$placeIdsString) {
        $this->addFlash('error', 'Вы не выбрали ни одного места!');
        return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
    }

    $placeIds = explode(',', $placeIdsString);

    $order = new Orders();
    $order->setClient($client);
    $order->setDate(new \DateTime());
    $entityManager->persist($order);

    foreach ($placeIds as $placeId) {
        $place = $placeRepository->find((int)$placeId);
        if (!$place) {
            continue;
        }

        $existingTicket = $ticketRepository->findOneBy([
            'session' => $session,
            'place' => $place,
            'status' => ['booked', 'paid', 'checked_in']
        ]);

         if ($existingTicket) {
            $this->addFlash('error', sprintf('Место №%d в ряду %d уже было куплено другим пользователем! Пожалуйста, выберите другие места.', $place->getNumber(), $place->getRow()));
            return $this->redirectToRoute('app_session_seats', ['id' => $session->getId()]);
        }

        $ticket = new Ticket();
        $ticket->setSession($session);
        $ticket->setPlace($place);
        $ticket->setStatus('booked');
        $ticket->setQrcode(bin2hex(random_bytes(10)));
        $ticket->setSession($session);
        $ticket->setPlace($place);
        
        $ticket->setOrder($order); 

        $entityManager->persist($ticket);
    }

    $entityManager->flush();

    $this->addFlash('success', 'Билеты успешно забронированы! Проверьте их в Личном Кабинете.');
    return $this->redirectToRoute('app_profile');
    }
}