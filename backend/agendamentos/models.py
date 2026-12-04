from django.db import models


class Quadra(models.Model):
    nome = models.CharField(max_length=100)
    tipo_piso = models.CharField(max_length=50)
    valor_hora = models.DecimalField(max_digits=8, decimal_places=2)
    ativa = models.BooleanField(default=True)
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)

    class Meta:
        ordering = ["nome"]

    def __str__(self) -> str:
        return f"{self.nome} ({self.tipo_piso})"


class Agendamento(models.Model):
    class Status(models.TextChoices):
        PENDENTE = "PENDENTE", "Pendente de Pagamento"
        CONFIRMADO = "CONFIRMADO", "Confirmado"
        CANCELADO = "CANCELADO", "Cancelado"
        EXPIRADO = "EXPIRADO", "Expirado"

    quadra = models.ForeignKey(
        Quadra,
        on_delete=models.PROTECT,
        related_name="agendamentos",
    )
    nome_cliente = models.CharField(max_length=120)
    telefone_cliente = models.CharField(max_length=20, db_index=True)
    data = models.DateField(db_index=True)
    horario_inicio = models.TimeField()
    status = models.CharField(
        max_length=15,
        choices=Status.choices,
        default=Status.CONFIRMADO,
    )

    slot_diario = models.PositiveSmallIntegerField(
        default=1,
        choices=[
            (1, "Primeira reserva"),
            (2, "Segunda reserva"),
        ],
        editable=False,
    )
    criado_em = models.DateTimeField(auto_now_add=True)
    cancelado_em = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["data", "horario_inicio"]

        constraints = [
            models.CheckConstraint(
                condition=models.Q(slot_diario__in=[1, 2]),
                name="ag_slot_1_2_valid",
            ),
            models.UniqueConstraint(
                fields=[
                    "telefone_cliente",
                    "data",
                    "slot_diario",
                ],
                condition=models.Q(
                    status__in=["PENDENTE", "CONFIRMADO"]
                ),
                name="ag_cli_dia_slot_act",
            ),
            models.UniqueConstraint(
                fields=[
                    "quadra",
                    "data",
                    "horario_inicio",
                ],
                condition=models.Q(
                    status__in=["PENDENTE", "CONFIRMADO"]
                ),
                name="ag_quad_data_hora_act",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.quadra.nome} - {self.data} {self.horario_inicio} ({self.nome_cliente})"

class ConfiguracaoLocalizacao(models.Model):
    latitude = models.FloatField()
    longitude = models.FloatField()

    class Meta:
        verbose_name = "Configuração de localização"
        verbose_name_plural = "Configuração de localização"

    def save(self, *args, **kwargs):
        # Mantém apenas um registro de configuração
        self.pk = 1
        super().save(*args, **kwargs)

    def __str__(self):
        return "Localização do estabelecimento"