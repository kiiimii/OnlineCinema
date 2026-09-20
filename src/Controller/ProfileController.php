<?php

namespace App\Controller;

use App\Entity\Administrator; // <-- Импортируем сущность Администратора
use App\Entity\Client;
use App\Repository\TicketRepository;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class ProfileController extends AbstractController
{
    #[Route('/profile', name: 'app_profile')]
    public function index(TicketRepository $ticketRepository): Response
    {
        $user = $this->getUser();
        
        if (!$user) {
            return $this->redirectToRoute('app_login');
        }

        if ($user instanceof Administrator) {
            return $this->redirectToRoute('admin');
        }

        if (!$user instanceof Client) {
            throw $this->createAccessDeniedException('Личный кабинет доступен только клиентам кинотеатра.');
        }

        $tickets = $ticketRepository->findTicketsByClient($user);

        $activeTickets = [];
        $pastTickets = [];
        $now = new \DateTime();

        foreach ($tickets as $ticket) {
            $sessionDate = $ticket->getSession()->getSessionDate();

            if ($sessionDate > $now) {
                $activeTickets[] = $ticket;
            } else {
                $pastTickets[] = $ticket;
            }
        }

        return $this->render('profile/index.html.twig', [
            'activeTickets' => $activeTickets,
            'pastTickets' => $pastTickets,
        ]);
    }
}
