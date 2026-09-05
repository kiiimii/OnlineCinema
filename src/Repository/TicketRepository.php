<?php
namespace App\Repository;
use App\Entity\Ticket;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

class TicketRepository extends ServiceEntityRepository {
    public function __construct(ManagerRegistry $registry) {
        parent::__construct($registry, Ticket::class);
    }

    /**
     * Выбирает все билеты конкретного клиента со всеми связями
     * @return Ticket[]
     */
    public function findTicketsByClient(\App\Entity\Client $client): array
    {
        return $this->createQueryBuilder('t')
            ->join('t.order', 'o')
            ->join('t.session', 's')
            ->join('s.film', 'f')
            ->leftJoin('s.hall', 'h')
            ->leftJoin('t.place', 'p')
            ->where('o.client = :client')
            ->setParameter('client', $client)
            ->orderBy('s.sessionDate', 'ASC') // Сначала ближайшие сеансы
            ->getQuery()
            ->getResult();
    }
}