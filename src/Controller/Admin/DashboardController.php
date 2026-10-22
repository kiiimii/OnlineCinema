<?php

namespace App\Controller;

namespace App\Controller\Admin;

use App\Controller\Admin\FilmCrudController;
use App\Controller\Admin\MovieSessionCrudController;
use App\Controller\Admin\MaintenanceTaskCrudController;
use App\Controller\Admin\TechnicanCrudController;
use Doctrine\ORM\EntityManagerInterface;
use Dompdf\Dompdf;
use Dompdf\Options;
use EasyCorp\Bundle\EasyAdminBundle\Attribute\AdminDashboard;
use EasyCorp\Bundle\EasyAdminBundle\Config\Dashboard;
use EasyCorp\Bundle\EasyAdminBundle\Config\MenuItem;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractDashboardController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

#[AdminDashboard(routePath: '/admin', routeName: 'admin')]
class DashboardController extends AbstractDashboardController
{
    private EntityManagerInterface $entityManager;

    public function __construct(EntityManagerInterface $entityManager)
    {
        $this->entityManager = $entityManager;
    }

    #[Route('/admin', name: 'admin_dashboard')]
    public function index(): Response
    {
        $conn = $this->entityManager->getConnection();

        $revenue = $conn->fetchOne("
            SELECT SUM(ticket_price::numeric) 
            FROM ticket 
            WHERE ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $ticketsCount = $conn->fetchOne("
            SELECT COUNT(*) 
            FROM ticket 
            WHERE ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $clientsCount = $conn->fetchOne("SELECT COUNT(*) FROM client") ?? 0;

        $activeClientsCount = $conn->fetchOne("
            SELECT COUNT(DISTINCT o.client_id) 
            FROM orders o
            JOIN ticket t ON o.order_id = t.order_id
            WHERE o.order_date >= CURRENT_DATE - INTERVAL '1 month'
              AND t.ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $topMovies = $conn->fetchAllAssociative("
            SELECT 
                f.film_name as name, 
                f.film_genre as genre,
                COUNT(t.ticket_id) as sold_tickets, 
                SUM(t.ticket_price::numeric) as total_revenue
            FROM film f
            JOIN session s ON f.film_id = s.film_id
            JOIN ticket t ON s.session_id = t.session_id
            WHERE t.ticket_status IN ('booked', 'paid', 'checked_in')
            GROUP BY f.film_id, f.film_name, f.film_genre
            ORDER BY total_revenue DESC, sold_tickets DESC
            LIMIT 5
        ");

        return $this->render('admin/dashboard.html.twig', [
            'revenue' => (float)$revenue,
            'ticketsCount' => $ticketsCount,
            'clientsCount' => $clientsCount,
            'activeClientsCount'=>$activeClientsCount,
            'topMovies' => $topMovies,
        ]);
    }

    #[Route('/admin/stats/pdf', name: 'admin_stats_pdf')]
    public function downloadStatsPdf(): Response
    {
        $this->denyAccessUnlessGranted('ROLE_ADMIN');

        $conn = $this->entityManager->getConnection();

        $revenue = $conn->fetchOne("
            SELECT SUM(ticket_price::numeric) 
            FROM ticket 
            WHERE ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $ticketsCount = $conn->fetchOne("
            SELECT COUNT(*) 
            FROM ticket 
            WHERE ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $clientsCount = $conn->fetchOne("
            SELECT COUNT(DISTINCT o.client_id) 
            FROM orders o
            JOIN ticket t ON o.order_id = t.order_id
            WHERE o.order_date >= CURRENT_DATE - INTERVAL '1 month'
              AND t.ticket_status IN ('booked', 'paid', 'checked_in')
        ") ?? 0;

        $topMovies = $conn->fetchAllAssociative("
            SELECT 
                f.film_name as name, 
                f.film_genre as genre,
                COUNT(t.ticket_id) as sold_tickets, 
                SUM(t.ticket_price::numeric) as total_revenue
            FROM film f
            JOIN session s ON f.film_id = s.film_id
            JOIN ticket t ON s.session_id = t.session_id
            WHERE t.ticket_status IN ('booked', 'paid', 'checked_in')
            GROUP BY f.film_id, f.film_name, f.film_genre
            ORDER BY total_revenue DESC, sold_tickets DESC
            LIMIT 10
        ");

        $html = $this->renderView('admin/stats_pdf.html.twig', [
            'revenue' => (float)$revenue,
            'ticketsCount' => $ticketsCount,
            'clientsCount' => $clientsCount,
            'topMovies' => $topMovies,
            'date' => new \DateTime(),
        ]);

        $pdfOptions = new Options();
        $pdfOptions->set('defaultFont', 'DejaVu Sans');

        $dompdf = new Dompdf($pdfOptions);
        $dompdf->loadHtml($html);
        $dompdf->setPaper('A4', 'portrait');
        $dompdf->render();

        $pdfContent = $dompdf->output();

        return new Response(
            $pdfContent,
            200,
            [
                'Content-Type' => 'application/pdf',
                'Content-Disposition' => 'attachment; filename="cinema-statistics-report.pdf"',
            ]
        );
    }

    public function configureDashboard(): Dashboard
    {
        return Dashboard::new()
            ->setTitle('My Cinema Admin');
    }

    public function configureMenuItems(): iterable
    {
        yield MenuItem::linkToDashboard('Панель статистики', 'fa fa-chart-line');
        
        yield MenuItem::section('Управление кинотеатром');
        yield MenuItem::linkTo(FilmCrudController::class, 'Фильмы', 'fas fa-film');
        yield MenuItem::linkTo(MovieSessionCrudController::class, 'Сеансы', 'fas fa-calendar');
        yield MenuItem::linkTo(MaintenanceTaskCrudController::class, 'Задачи техникам', 'fas fa-screwdriver-wrench');
        yield MenuItem::linkTo(TechnicanCrudController::class, 'Техники', 'fas fa-user-gear');
    }
}
